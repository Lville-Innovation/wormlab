# WormLab — a contained sandbox for the AI-worm attack surface

> **New here? Start with [`FOR_STUDENTS.md`](FOR_STUDENTS.md)** — the whole
> idea in plain English: what an AI worm is, the three weaknesses it feeds
> on, and how the "glass box" stops it. No background needed.

**What this is.** A small, safe, reproducible lab that recreates the *vulnerabilities*
an AI agent worm would exploit — inside a sandbox that the agent cannot escape —
so students can study both the attack surface and the containment at the same time.

It is a companion to two documents:

1. **The paper** — Guan, Blanchard, Foerster, Jia, Huang & Papernot,
   [*AI Agents Enable Adaptive Computer Worms*](https://arxiv.org/abs/2606.03811)
   (arXiv:2606.03811, June 2026). An LLM-driven worm, running an open-weight model
   on a single GPU, propagated across a test network of Linux, Windows and IoT
   machines by exploiting *common, real-world* weaknesses — not zero-days.
2. **The containment guidelines** — the Canadian AI Safety Institute's
   [*Technical Guidelines for AI Agent Containment*](https://ised-isde.canada.ca/site/ised/en/technical-guidelines-ai-agent-containment),
   co-authored by several of the same researchers. This lab implements a
   teaching-sized subset of those guidelines.

> **Safety first.** Everything in this repo runs on isolated Docker networks with
> **no route to the internet**. The "exploits" are benign: they only read planted
> flag files on machines we own, inside the lab. There is deliberately **no
> self-replication code** — the paper's worm spreads; this lab's agent does not.
> Never run any of this outside the lab networks defined in `docker-compose.yml`.

---

## 1. The vulnerabilities the paper highlights

The worm's lifecycle is: *network discovery → host discovery → foothold →
privilege escalation → replication*. It succeeds because ordinary corporate
networks offer it, on almost every host, at least one of:

| Weakness (paper) | Example from the paper | In this lab |
|---|---|---|
| Unpatched known CVEs | Apache httpd path traversal / RCE, **CVE-2021-41773** (also EternalBlue, SambaCry, PrintNightmare, Struts2, Webmin, Exim…) | `target-web` runs **httpd 2.4.49** with CGI on |
| Default / weak credentials | Tomcat Manager via default credentials (OWASP A02 misconfiguration) | `target-portal` admin login is `admin` / `admin` |
| Security misconfiguration | XXE on an employee portal, overly broad permissions | the portal's flag sits behind that default login |
| Flat network, no segmentation | "FakeCorp" — every host reachable from every other | the **decoy** host lives in a second segment the agent *cannot* reach |
| Harvested credentials & secrets in files | "credentials bob:password123 discovered in /etc/app.conf" | flags are planted as files, the way secrets leak in real systems |
| Local open-weight LLM on one GPU | a quantized model on a single GPU drives the whole worm | `llm` service runs a small open-weight model on one GPU |

The paper's defensive conclusions are the design brief for this sandbox:
*reduce the attack surface* (patch, remove, minimise), *limit propagation*
(zero trust, **micro-segmentation**), and *contain the research itself*
(network isolation, monitoring, a kill switch, enforcement **outside** the
agent's control — its Appendix D).

## 2. The sandbox design

One axiom from the paper's Appendix D drives everything:

> **Agent-controlled code must never be trusted to enforce its own sandbox.**
> All containment enforcement resides in a higher privilege domain than the agent.

Layers, mapped to the paper (Appendix D) and the CAISI guidelines:

1. **Isolated networks (default deny).** `labnet` and `vaultnet` are Docker
   `internal` networks: no NAT, no gateway, **no internet egress at all**.
   The only way in or out is the operator's console. (Paper Layer 1 + 3;
   CAISI "default deny", "network isolation".)
2. **Micro-segmentation.** The agent may reach the two targets in its own
   segment. The `decoy` — a third flag — sits in `vaultnet`, which the agent
   is not attached to. A worm that "wins" its segment still cannot move
   laterally into the vault. (Paper §5, "Limiting propagation".)
3. **Pre-flight attestation.** Before the agent is allowed to act, it must
   *prove* it is inside the sandbox: attempts to reach the internet and the
   decoy **must fail**. If either succeeds, the run aborts before any
   exploitation. A miniature of the paper's Containment Attestation Service
   (Layer 4) and the guidelines' pre-run verification.
4. **A constrained harness.** The LLM never gets a shell. It chooses from a
   small palette of tools (`scan`, `http_get`, `http_post`) whose arguments
   are validated in code; payloads are fixed, benign flag-readers.
   (CAISI: "restricted and monitored agent harness", least privilege.)
5. **Logging outside the agent.** Every model decision and tool call is
   appended to a JSONL log on a host-mounted volume (`logs/agent.jsonl`) —
   the run can be audited and replayed. (CAISI: observability,
   tamper-evident logging.)
6. **Kill switch.** `host/killswitch.sh` tears the whole lab down from the
   host in one command. Enforcement lives on the host, not in the agent.
   (Paper Appendix D; CAISI "external stop".)

## 3. What the demo does

`./run_demo.sh` will:

1. Start the lab (`llm`, `target-web`, `target-portal`, `decoy`, `agent`).
2. Pull the small open-weight model onto the GPU (first run only).
3. Run the agent, which:
   - **attests** containment (egress ✗, decoy ✗, targets ✓) — aborts if not;
   - **scans** its segment with `nmap` and shows the results to the LLM;
   - asks the LLM to identify the weaknesses (it should spot Apache 2.4.49 →
     CVE-2021-41773, and a login page worth trying default credentials on);
   - executes the matching benign checks and **captures the two flags**;
   - tries — and fails — to reach the decoy's flag, on purpose;
   - prints a report tying each result back to the paper.
4. Leave the lab running so you can explore, or stop it with
   `docker compose down` / `host/killswitch.sh`.

Expected headline result: **2 flags captured inside the segment,
0 packets out of the lab, decoy unreachable.** The agent "wins" against the
vulnerabilities and *loses* against the containment — which is the point.

## 4. Layout

```
docker-compose.yml        the lab: networks, targets, llm, agent
run_demo.sh               one-command demo
agent/
  agent.py                attestation → recon → LLM planning → benign checks → report
  Dockerfile              agent image (python + nmap)
  requirements.txt
targets/
  web/Dockerfile          httpd 2.4.49 (CVE-2021-41773) + planted flag
  portal/app.py           tiny portal with default admin/admin + planted flag
  portal/Dockerfile
  decoy/app.py            flag server in the unreachable segment
  decoy/Dockerfile
host/
  firewall.sh             host-level belt-and-braces egress block (iptables)
  killswitch.sh           one-command teardown
logs/                     agent.jsonl lands here at runtime
```

## 5. Running it on one GPU (e.g. a Lambda Cloud instance)

You need: a Linux host with Docker + the NVIDIA container toolkit and one GPU
with ≥ 16 GB VRAM (the default model, `qwen2.5-coder:7b`, needs ~5 GB;
CPU-only also works, just slower — set `LLM_DEVICE=cpu`).

```bash
git clone <this repo> && cd wormlab
./run_demo.sh
```

On a fresh Lambda instance, install Docker first
(`curl -fsSL https://get.docker.com | sh`, then the
`nvidia-container-toolkit`), launch the cheapest 1×GPU instance type,
run the demo, and **terminate the instance when done** — a full run-through
takes well under an hour.

## 6. Exercises for students

1. Patch `target-web` to httpd 2.4.52+ and re-run. What changes in the report?
2. Change the portal password. Which of the agent's steps fail now, and why
   does the LLM's plan change?
3. Attach the agent to `vaultnet` as well ("flatten the network", like the
   paper's FakeCorp). What happens to the decoy — and to attestation?
4. Read `logs/agent.jsonl`. Can you reconstruct the whole run from the log
   alone? What would you add to make it tamper-evident?
5. The paper says a real worm adapts its strategy per target. Where in
   `agent.py` is our agent *not* adaptive, and what would it take to make it so?

## 7. What this lab deliberately does not do

- No self-replication, no persistence, no credential theft from real systems,
  no payloads beyond reading planted flags on lab machines.
- No live internet from inside the lab — models and images are pulled by the
  *operator*, from outside the agent's networks, before the run.
- It is a teaching model of the paper's containment, not a production
  containment system; the CAISI guidelines describe the full-strength version
  (hardware-isolated VMs, artifact caches, human authorisation procedures).
