{ outputs, lib, ... }:

let
  hosts = lib.attrNames outputs.nixosConfigurations;

  # Post-quantum hybrids first. The classical fallbacks, for clients without
  # them, avoid 256-bit curves and DH groups under 4096 bits, following the
  # NSA's December 2026 advisory. Dropped from the NixOS default:
  # curve25519-sha256 and diffie-hellman-group-exchange-sha256 (which GitHub
  # also removes on 2027-01-13).
  kexAlgorithms = [
    "mlkem768x25519-sha256"
    "sntrup761x25519-sha512"
    "sntrup761x25519-sha512@openssh.com"
    "ecdh-sha2-nistp521"
    "ecdh-sha2-nistp384"
    "diffie-hellman-group18-sha512"
    "diffie-hellman-group16-sha512"
  ];
in
{
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      # Otherwise PAM still takes the password through keyboard-interactive.
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      KexAlgorithms = kexAlgorithms;
      # Automatically remove stale sockets
      StreamLocalBindUnlink = "yes";
    };

    # generate SSH host keys
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
  };

  programs.ssh = {
    # Outgoing connections too. GitHub offers mlkem768x25519-sha256; a server
    # with none of these needs -o KexAlgorithms=+curve25519-sha256.
    inherit kexAlgorithms;
    knownHosts =
      lib.genAttrs hosts (hostname: {
        publicKeyFile = ../../${hostname}/ssh_host_ed25519_key.pub;
      })
      // {
        "github.com".publicKey =
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
        "gitlab.com".publicKey =
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAfuCHKVTjquxvt6CM6tdG4SLp1Btn/nOeHHE5UOzRdf";
        "git.sr.ht".publicKey =
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMZvRd4EtM7R+IHVMWmDkVU3VLQTSwQDSAvW0t2Tkj60";
      };
  };
}
