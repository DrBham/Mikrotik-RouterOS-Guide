# chr-start.rsc
# Gives a CHR the same starting point as a hAP lite with its default configuration.
# Source of the settings: https://manual.mikrotik.com/assets/167706790_RouterMode.txt
#
# Usage: copy this file to the router, then run
#   /system/reset-configuration no-defaults=yes keep-users=yes skip-backup=yes run-after-reset=chr-start.rsc

# Change these three lines if your ports are different.
# "mgmt" is an extra port for WinBox. Leave it empty if you do not have one.
:local wan "ether1"
:local lan {"ether2";"ether3";"ether4"}
:local mgmt ""

# After a reboot, the ports can appear a little later than the script starts.
:local count 0
:while ($count < 30 && [:len [/interface/find name=$wan]] = 0) do={ :set count ($count + 1); :delay 1s }

# LAN and WAN
/interface/list/add name=WAN comment="defconf"
/interface/list/add name=LAN comment="defconf"
/interface/bridge/add name=bridge protocol-mode=rstp comment="defconf"
:foreach port in=$lan do={
  :if ([:len [/interface/find name=$port]] > 0) do={ /interface/bridge/port/add bridge=bridge interface=$port comment="defconf" }
}
/interface/list/member/add list=LAN interface=bridge comment="defconf"
/interface/list/member/add list=WAN interface=$wan comment="defconf"
:if ($mgmt != "") do={ /interface/list/member/add list=LAN interface=$mgmt comment="management" }

# Addresses, DHCP, and DNS
/ip/address/add address=192.168.88.1/24 interface=bridge comment="defconf"
/ip/pool/add name=default-dhcp ranges=192.168.88.10-192.168.88.254
/ip/dhcp-server/add name=defconf address-pool=default-dhcp interface=bridge lease-time=10m disabled=no
/ip/dhcp-server/network/add address=192.168.88.0/24 gateway=192.168.88.1 dns-server=192.168.88.1 comment="defconf"
/ip/dns/set allow-remote-requests=yes
/ip/dns/static/add name=router.lan address=192.168.88.1 comment="defconf"
# A new CHR can already have a DHCP client on ether1.
:if ([:len [/ip/dhcp-client/find interface=$wan]] = 0) do={ /ip/dhcp-client/add interface=$wan disabled=no comment="defconf" }

# IPv4 firewall and NAT
/ip/firewall/nat/add chain=srcnat out-interface-list=WAN ipsec-policy=out,none action=masquerade comment="defconf: masquerade"
/ip/firewall/filter/add chain=input action=accept connection-state=established,related,untracked comment="defconf: accept established,related,untracked"
/ip/firewall/filter/add chain=input action=drop connection-state=invalid comment="defconf: drop invalid"
/ip/firewall/filter/add chain=input action=accept protocol=icmp comment="defconf: accept ICMP"
/ip/firewall/filter/add chain=input action=accept dst-address=127.0.0.1 comment="defconf: accept to local loopback (for CAPsMAN)"
/ip/firewall/filter/add chain=input action=drop in-interface-list=!LAN comment="defconf: drop all not coming from LAN"
/ip/firewall/filter/add chain=forward action=accept ipsec-policy=in,ipsec comment="defconf: accept in ipsec policy"
/ip/firewall/filter/add chain=forward action=accept ipsec-policy=out,ipsec comment="defconf: accept out ipsec policy"
/ip/firewall/filter/add chain=forward action=fasttrack-connection connection-state=established,related comment="defconf: fasttrack"
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related,untracked comment="defconf: accept established,related, untracked"
/ip/firewall/filter/add chain=forward action=drop connection-state=invalid comment="defconf: drop invalid"
/ip/firewall/filter/add chain=forward action=drop connection-state=new connection-nat-state=!dstnat in-interface-list=WAN comment="defconf: drop all from WAN not DSTNATed"

# IPv6 firewall
/ipv6/firewall/address-list/add list=bad_ipv6 address=::/128 comment="defconf: unspecified address"
/ipv6/firewall/address-list/add list=bad_ipv6 address=::1 comment="defconf: lo"
/ipv6/firewall/address-list/add list=bad_ipv6 address=fec0::/10 comment="defconf: site-local"
/ipv6/firewall/address-list/add list=bad_ipv6 address=::ffff:0:0/96 comment="defconf: ipv4-mapped"
/ipv6/firewall/address-list/add list=bad_ipv6 address=::/96 comment="defconf: ipv4 compat"
/ipv6/firewall/address-list/add list=bad_ipv6 address=100::/64 comment="defconf: discard only "
/ipv6/firewall/address-list/add list=bad_ipv6 address=2001:db8::/32 comment="defconf: documentation"
/ipv6/firewall/address-list/add list=bad_ipv6 address=2001:10::/28 comment="defconf: ORCHID"
/ipv6/firewall/address-list/add list=bad_ipv6 address=3ffe::/16 comment="defconf: 6bone"
/ipv6/firewall/filter/add chain=input action=accept connection-state=established,related,untracked comment="defconf: accept established,related,untracked"
/ipv6/firewall/filter/add chain=input action=drop connection-state=invalid comment="defconf: drop invalid"
/ipv6/firewall/filter/add chain=input action=accept protocol=icmpv6 comment="defconf: accept ICMPv6"
/ipv6/firewall/filter/add chain=input action=accept protocol=udp port=33434-33534 comment="defconf: accept UDP traceroute"
/ipv6/firewall/filter/add chain=input action=accept protocol=udp dst-port=546 src-address=fe80::/10 comment="defconf: accept DHCPv6-Client prefix delegation."
/ipv6/firewall/filter/add chain=input action=accept protocol=udp dst-port=500,4500 comment="defconf: accept IKE"
/ipv6/firewall/filter/add chain=input action=accept protocol=ipsec-ah comment="defconf: accept ipsec AH"
/ipv6/firewall/filter/add chain=input action=accept protocol=ipsec-esp comment="defconf: accept ipsec ESP"
/ipv6/firewall/filter/add chain=input action=accept ipsec-policy=in,ipsec comment="defconf: accept all that matches ipsec policy"
/ipv6/firewall/filter/add chain=input action=drop in-interface-list=!LAN comment="defconf: drop everything else not coming from LAN"
/ipv6/firewall/filter/add chain=forward action=accept connection-state=established,related,untracked comment="defconf: accept established,related,untracked"
/ipv6/firewall/filter/add chain=forward action=drop connection-state=invalid comment="defconf: drop invalid"
/ipv6/firewall/filter/add chain=forward action=drop src-address-list=bad_ipv6 comment="defconf: drop packets with bad src ipv6"
/ipv6/firewall/filter/add chain=forward action=drop dst-address-list=bad_ipv6 comment="defconf: drop packets with bad dst ipv6"
/ipv6/firewall/filter/add chain=forward action=drop protocol=icmpv6 hop-limit=equal:1 comment="defconf: rfc4890 drop hop-limit=1"
/ipv6/firewall/filter/add chain=forward action=accept protocol=icmpv6 comment="defconf: accept ICMPv6"
/ipv6/firewall/filter/add chain=forward action=accept protocol=139 comment="defconf: accept HIP"
/ipv6/firewall/filter/add chain=forward action=accept protocol=udp dst-port=500,4500 comment="defconf: accept IKE"
/ipv6/firewall/filter/add chain=forward action=accept protocol=ipsec-ah comment="defconf: accept ipsec AH"
/ipv6/firewall/filter/add chain=forward action=accept protocol=ipsec-esp comment="defconf: accept ipsec ESP"
/ipv6/firewall/filter/add chain=forward action=accept ipsec-policy=in,ipsec comment="defconf: accept all that matches ipsec policy"
/ipv6/firewall/filter/add chain=forward action=drop in-interface-list=!LAN comment="defconf: drop everything else not coming from LAN"

# Who can find and reach the router without an IP address
/ip/neighbor/discovery-settings/set discover-interface-list=LAN
/tool/mac-server/set allowed-interface-list=LAN
/tool/mac-server/mac-winbox/set allowed-interface-list=LAN
