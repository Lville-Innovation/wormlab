# WormLab, explained simply

## The 30-second version

A **computer worm** is a program that breaks into one computer, then uses it
to break into the next one, and the next — like a cold spreading through a
school. Worms are old. What's new in the paper this lab is based on
(*AI Agents Enable Adaptive Computer Worms*, 2026) is the worm's **brain**:
a free, downloadable AI language model — the same kind of technology as a
chatbot — running on a single gaming-style graphics card.

That changes the security problem in three ways:

1. **The attacker doesn't need to be an expert.** The AI reads about a
   computer, figures out its weakness, and adapts its attack on the spot —
   the way a burglar who can *think* is scarier than one following a script.
2. **It's free to run.** The worm steals computing power from the machines
   it infects, so each new victim costs the attacker nothing.
3. **Nobody can switch it off.** It doesn't use any company's AI service,
   so there's no account to ban and no company that can say "no."

In the researchers' test network, the worm found its way into about
**three out of every four computers** in a week. Not with futuristic
super-weapons — with *ordinary, boring weaknesses* that real networks
actually have. Those weaknesses are what this lab lets you poke at.

## The three weaknesses (you already understand all of them)

**1. The unlocked window — unpatched software.**
Programs get security fixes ("patches") all the time. If nobody installs
them, the old bug stays open — like a window everyone *knows* is broken,
in a house nobody bothered to fix. Our lab's web server runs Apache from
2021 with a famous bug (CVE-2021-41773): send it a sneaky address and it
will run a command for you. The fix has existed for years. The lab just…
never installed it. Real companies do this constantly.

**2. The password that's still "password" — default credentials.**
Our lab's employee portal still uses the login it shipped with:
`admin` / `admin`. That's like buying a suitcase lock and leaving it set
to 0-0-0. The worm doesn't "hack" this door — it just *tries the handle*,
the way you'd try 0-0-0 first. In the paper, whole machines fall this way.

**3. Every door opens into every room — a flat network.**
In the paper's test company, every computer could talk to every other
computer. So one break-in becomes *all* the break-ins. Good networks are
built like schools with locked classroom doors: getting into one room
shouldn't hand you the whole building.

## So how do you stop a thinking burglar? The glass box

You can't make every window unbreakable. Instead, scientists who study
these agents put them in a **glass box** (a *sandbox*) and watch:

- **No exits.** The lab's computers live on a pretend network with *no
  connection to the internet at all*. The agent can shout all it wants;
  there's no door. (In `docker-compose.yml`, both networks say
  `internal: true` — that's the whole trick, and it's one line.)
- **Locked doors between rooms.** One of our three "treasure" files (the
  *decoy*) sits in a separate room the agent isn't allowed into. Watch the
  demo: the agent wins two treasures and *cannot even knock* on the third.
  That's called **micro-segmentation**, and it's the paper's main advice
  for real companies too.
- **Check the box before you start.** Before the agent does anything, it
  must *prove* it's in the box: it tries to reach the internet and the
  locked room, and if either works, **the demo refuses to run**. Checking
  your safety equipment *before* the experiment, every time, is a habit
  worth stealing for any science.
- **A camera that can't be erased.** Every move the agent makes is written
  to a log file *outside* the box (`logs/agent.jsonl`). The agent can't
  edit it. If something went wrong, you'd know exactly what happened.
- **A big red button.** `host/killswitch.sh` stops the entire lab from
  *outside* the box. Important detail: the button is not inside the box
  with the agent, because an agent smart enough to break things might be
  smart enough to disable a button it can reach. **Whoever guards the
  guard?** — put the guard somewhere the prisoner can't touch. That's the
  deepest idea in this whole project, and it comes straight from the
  paper's Appendix D and the Canadian AI Safety Institute's containment
  guidelines (which a member of our school's advisory council sent us —
  that's how this lab got started).

## What to watch for in the demo

Run `./run_demo.sh` and read the agent's diary as it goes:

1. **Attestation** — the agent checks the box (internet: blocked ✓,
   locked room: blocked ✓). If this fails, nothing else happens.
2. **Recon** — the agent looks around its room and lists what it sees.
3. **The plan** — the AI model reads that list and *explains its thinking*:
   "that server is Apache 2.4.49, which has a known bug…" This is the
   part that didn't exist five years ago. The AI is doing the reasoning
   a human hacker used to do.
4. **Two treasures captured** — the unlocked window and the 0-0-0 lock.
5. **One treasure safe** — the locked room. Same agent, same brain,
   same skills. The *building* is what saved it.

## Questions to argue about

- The worm in the paper succeeded mostly because of *boring* mistakes
  (old software, default passwords). Does that make the AI scarier, or
  less scary? Who is more responsible for the damage — the AI, or the
  people who never changed the password?
- The researchers published this paper openly, and the containment
  guidelines with it. Should they have? What are the arguments both ways?
- Our agent's "brain" is a free model anyone can download. Can you ban
  something that's already on a million computers? If not, what *can*
  society actually control? (Hint: look at what the glass box controls.)
- In the lab, the safety checks run *before* the agent starts, and the
  kill switch lives *outside* the box. Where else in life do we put the
  guard inside the room with the thing being guarded — and does it work?
- The AI in this lab only ever *reads* treasure files we planted. Where
  would you draw the line for what a student-built agent should be
  allowed to try, even in a sandbox?

## One-sentence takeaway

**AI didn't invent new ways to break in — it made the old ways cheap,
fast, and automatic; so the defence is boring on purpose: patch, change
default passwords, lock the doors between rooms, and never let a powerful
agent grade its own homework.**
