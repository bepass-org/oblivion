# Oblivion - Unofficial Warp Client

"Internet, for all or none!"

Oblivion provides secure, optimized internet access through a user-friendly app
using Cloudflare Warp technology.

It is built on [Aether](https://github.com/CluvexStudio/Aether), a user-space
Warp core written in Rust that speaks MASQUE and WireGuard, and runs on Android,
Windows and Linux from one codebase.

![oblivion3.jpg](media/oblivion3.jpg)

## Features

- **Two transports**: MASQUE over QUIC/HTTP-3 or HTTP/2, and classic WireGuard.
- **Gool**: WireGuard carried inside MASQUE and dialled from inside WARP through
  a public NAT64, so the tunnel comes out in the NAT64's country. You can pick the
  country or turn it off. The older WARP-in-WARP stays as Classic Gool.
- **Handshake abroad**: the HTTP/3 handshake can go through Psiphon in another
  country, or a proxy of your own, and the connection then moves to your own line.
  The exit stays abroad and the traffic goes direct.
- **TLS camouflage**: let the core rotate through Cloudflare's own server names,
  pin one or give a list, hide it with ECH, and send the ClientHello in pieces.
  The ClientHello copies Chrome (with post-quantum keys), Chrome 120, Firefox,
  Python or Go down to its groups, signatures and extensions, or takes values of
  your own. HTTP/3 can open with a STUN request or a QUIC v2 packet for networks
  that cut unknown UDP flows.
- **Psiphon and Tor**: each can run alone, inside the WARP tunnel (WARP, then
  Psiphon or Tor) or around it (Psiphon or Tor, then WARP). Psiphon starts from the
  server list shipped with the app; Tor can reach its network through bridges.
- **Gateway finder and new keys**: scan once for a gateway that works on your
  network and keep it, even through Psiphon or Tor in front of WARP, or register
  fresh WARP keys and see each key's device and addresses.
- **The command itself**: see the exact command the app runs, copy it, or run one
  you wrote by hand.
- **Zero Trust**: connect as a managed device on your organization's Cloudflare
  account, with an emailed code, a service token or a token you hold.
- **Traffic rules**: block a destination, or send it straight out around the
  tunnel.
- **Logs**: the app, the core and the tunnel each have their own channel, with
  search, level filters, a choice of timestamps, addresses hidden before you copy
  or share, and a history of errors that survives a restart.
- **Android**: split tunnelling by app, a Quick Settings tile, always-on VPN, and
  remote control navigation on Android TV.
- **Persian and English**.

## Quick Start

1. **Download**: Grab the build for your platform from our
   [Releases](https://github.com/bepass-org/oblivion/releases) page and install it.

2. **Connect**: Launch Oblivion and hit the switch button.

On Android the app runs as a VPN service and needs no root. On Windows and Linux
it exposes a local SOCKS5 proxy, and full device routing needs administrator
rights.

### Sharing the proxy on your network

Turn on **Allow LAN access** under Settings → Advanced and connect. Other devices
on the same network can then use the phone or computer as a proxy: SOCKS5 on its
local IP address and the SOCKS5 port (1819 by default), or HTTP on the next port
(1820).

## Building the Project

### Prerequisites

- Flutter 3.50 or newer
- Rust (stable) for the Aether core and the FFI bridge
- Go for the Psiphon engine and lyrebird, the bridge transport Tor uses
- Python 3 and OpenSSL to fetch and check the Psiphon server list
- Android NDK r28 (28.2.13676358), and JDK 17 to 25, for Android builds
- CMake, Ninja, Clang, `libgtk-3-dev`, `libx11-dev` and `libxi-dev` for Linux
  builds; the tests need the last three as well
- Visual Studio with its Clang tools, GNU make and Git for Windows for Windows
  builds

### Clone with the submodules

The Aether core and hev-socks5-tunnel live in their own repositories and are
linked here as submodules, so clone recursively:

```sh
git clone --recursive https://github.com/bepass-org/oblivion.git
```

If you already cloned without `--recursive`:

```sh
git submodule update --init --recursive
```

### Build

```sh
tools/fetch-psiphon-servers.sh
flutter pub get

flutter build apk --release --split-per-abi
flutter build apk --release
flutter build linux --release
flutter build windows --release
```

`tools/fetch-psiphon-servers.sh` downloads the newest Psiphon server list and
checks its signature before the app bundles it; a build without it ships no
list, and Psiphon then waits for a download on its first start.

The Android build cross compiles the Aether core for each ABI on the fly, so the
first build takes a while. Add `--target-platform android-arm64` to build for one
ABI only.

Release APKs are signed when `android/key.properties` exists, and fall back to
the debug key when it does not.

## Get Involved

We're a community-driven project, aiming to make the internet accessible for all. Whether you want to contribute code, suggest features, or need some help, we'd love to hear from you! Check out our [GitHub Issues](https://github.com/bepass-org/oblivion/issues) or submit a pull request.

## Acknowledgements and Credits

This project makes use of several open-source tools and libraries, and we are grateful to the developers and communities behind these projects. In particular, we would like to acknowledge:

### Cloudflare Warp

- **Project**: Cloudflare Warp
- **Website**: [Cloudflare Warp](https://www.cloudflare.com/products/warp/)
- **License**: [License information](https://www.cloudflare.com/application/terms/)
- **Description**: Cloudflare Warp is a technology that enhances the security and performance of Internet applications. We use it in our project for its efficient and secure network traffic routing capabilities.

### Aether

- **Project**: Aether
- **GitHub Repository**: [Aether on GitHub](https://github.com/CluvexStudio/Aether)
- **License**: [GNU Affero General Public License v3.0](https://github.com/CluvexStudio/Aether/blob/main/LICENSE)
- **Description**: Aether is the Warp core this app is built on. It implements MASQUE over QUIC and HTTP/2, WireGuard, endpoint discovery, obfuscation and Cloudflare Zero Trust enrolment, and exposes the tunnel as a local proxy.

Please note that the use of these tools is governed by their respective licenses, and you should consult those licenses for terms and conditions of use.

## License

This project is licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License - see the [CC BY-NC-SA 4.0 License](https://creativecommons.org/licenses/by-nc-sa/4.0/) for details.

### Summary of License

The CC BY-NC-SA 4.0 License is a free, copyleft license suitable for non-commercial use. Here's what it means for using this project:

- **Attribution (BY)**: You must give appropriate credit, provide a link to the license, and indicate if changes were made. You may do so in any reasonable manner, but not in any way that suggests the licensor endorses you or your use.

- **NonCommercial (NC)**: You may not use the material for commercial purposes.

- **ShareAlike (SA)**: If you remix, transform, or build upon the material, you must distribute your contributions under the same license as the original.

This summary is only a brief overview. For the full legal text, please visit the provided link.
