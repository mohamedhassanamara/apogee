import 'dart:io';

/// An address a laptop could use, with a guess at what kind of network it belongs to.
class LocalAddress {
  const LocalAddress(this.ip, this.interface, this.kind);
  final String ip, interface;
  final NetworkKind kind;
  @override
  String toString() => '$ip ($interface, ${kind.name})';
}

enum NetworkKind { wifi, hotspot, other }

/// Picks usable addresses, best first. Mobile data, VPN tunnels and self-assigned addresses can never be reached by a laptop.
List<LocalAddress> rankAddresses(Iterable<(String interface, String ip)> found) {
  final out = <LocalAddress>[];
  for (final (name, ip) in found) {
    if (ip.contains(':') || ip.startsWith('127.') || ip.startsWith('169.254.') || ip == '0.0.0.0') continue;
    if (RegExp(r'^(lo|pdp_ip|utun|ipsec|awdl|llw|gif|stf|XHC|rmnet|ccmni|v4-|tun|ppp|dummy|p2p)').hasMatch(name)) continue;
    // Android names its own hotspot ap0, swlan0 or ap_br_wlan0, depending on the maker.
    final kind = RegExp('^(bridge|ap|swlan|softap)').hasMatch(name) || ip.startsWith('172.20.10.')
        ? NetworkKind.hotspot
        : name.startsWith('en') || name.startsWith('wl') || name.startsWith('eth')
        ? NetworkKind.wifi
        : NetworkKind.other;
    out.add(LocalAddress(ip, name, kind));
  }
  int score(LocalAddress a) => a.interface == 'en0' ? 0 : 1 + a.kind.index;
  return out..sort((a, b) => score(a) != score(b) ? score(a).compareTo(score(b)) : a.interface.compareTo(b.interface));
}

Future<List<LocalAddress>> localAddresses() async => rankAddresses([
  for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4))
    for (final a in i.addresses) (i.name, a.address),
]);
