#!/bin/sh
# Host-level belt-and-braces egress block (paper, Appendix D, Layers 1+3).
#
# docker-compose already puts the lab on `internal` networks (no gateway),
# but containment should not depend on a single mechanism — so on the HOST
# we also drop, in the DOCKER-USER chain, any forwarded packet whose
# destination lies outside its own lab subnet. Container-to-container
# traffic inside one subnet never crosses this chain, so the lab itself
# keeps working; everything else is dropped.
#
# Run once per host boot:  sudo ./host/firewall.sh
set -e
for subnet in 172.28.0.0/24 172.30.0.0/24; do
  iptables -C DOCKER-USER -s "$subnet" ! -d "$subnet" -j DROP 2>/dev/null || \
  iptables -I DOCKER-USER -s "$subnet" ! -d "$subnet" -j DROP
done
echo "Lab egress block installed in DOCKER-USER."
