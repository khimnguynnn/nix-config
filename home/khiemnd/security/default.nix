{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Security / pentest lab tooling for TryHackMe, HackTheBox and CTFs.
  # Educational use only. Versions are pinned by the flake lock.
  #
  # Notes:
  #   - TryHackMe lab access uses OpenVPN (.ovpn files): `sudo openvpn <file>.ovpn`.
  #   - metasploit's msfconsole runs standalone; the search DB needs a running
  #     postgres (`msfdb init`). The postgresql *client* lives in ../devops.
  #   - hashcat needs an OpenCL/GPU runtime to use the GPU; it falls back to CPU
  #     otherwise. GPU plumbing is handled by the host graphics module, not here.
  #   - SecLists ships at ${pkgs.seclists}/share/wordlists/seclists and the
  #     classic rockyou.txt at ${pkgs.wordlists}/share/wordlists/rockyou.txt.
  home.packages = with pkgs; [
    # --- lab connectivity (required for THM) ---
    # Also provided system-wide (with the networkmanager-openvpn plugin) in
    # ../../../modules/networking/networkmanager.nix; kept here too so the
    # security toolkit is self-contained. Same derivation, so Nix dedupes it.
    openvpn

    # --- recon / port scanning ---
    rustscan
    masscan
    # nmap already provided in ../terminal/cli.nix

    # --- web enumeration ---
    gobuster
    feroxbuster
    ffuf
    dirb
    nikto
    whatweb
    wpscan

    # --- SMB / Windows enumeration ---
    enum4linux-ng
    smbmap
    nbtscan
    samba # smbclient

    # --- wordlists ---
    seclists
    wordlists # includes rockyou.txt

    # --- exploitation ---
    metasploit
    exploitdb # searchsploit
    sqlmap
    netexec # successor to crackmapexec
    python3Packages.impacket # impacket-* scripts (secretsdump, psexec, GetNPUsers, ...)
    netcat-openbsd # `nc` reverse-shell listener

    # --- password / hash cracking ---
    john # John the Ripper
    hashcat
    thc-hydra
    hashid
    hash-identifier

    # --- web proxy ---
    burpsuite # Community Edition

    # --- pivoting / tunneling ---
    chisel
    ligolo-ng
    proxychains-ng

    # --- reverse engineering / binary exploitation ---
    gdb
    gef # GDB enhancement (pwndbg-style)
    radare2
    ghidra
    python3Packages.pwntools

    # --- forensics / steganography ---
    binwalk
    steghide
    exiftool
    foremost
  ];
}
