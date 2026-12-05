{
  config,
  lib,
  vars,
  ...
}:

lib.mkIf config.custom.core.enable {
  users.users.${vars.user} = {
    isNormalUser = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    openssh = {
      authorizedKeys.keys = [
        "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCfgHglXosleHgmCRMtgLbCEeJE3Xyd80IjXC1sAIB6AJHn1u5fKvR/ECL/0QbitW1KXxb8AwPYXuZc/gdtlloMgZcBEH1IINDFjk2YqWSzzxfkT2ZCtIThgmGR4oVkS+O2Nc1qjhvCuoqmjp4CzdqdQrYXQnY1hrbB9Cj2M0Mg1mBVgUzSLIuJ4AMXotf+nBkGTAS+WFPNc+80ylyUIu6vie5ijhQT92yqA5ixQdqJiwKzsdMc0tM6IpHNv/vddV9nZ3+7dycpGv7Qk9MdJacssE0BQ7hdU+NJSOrLVTZ7OnvDLNBQ26VSAYmBLFJBx/J7ZZozq0xaoQHbvfgKD78jTqDjIRzvzPAUPBT3vXtFbNUxvw7HyxMC292IJKa1itConUa8vzbIO89I1YHKj3fM/RK6W66UedYPXBcpS4RcfO4+RYyZEvzwZpKrPDrSLqRHelnLLa5DAjaO8g5C+wrYcMDbVdXYikDpoLTWSLlR29XMu+NDpY1No4ZP0JlEuugWmAOAHDvX8hKoOeB3TcLt+tPNBsu3uyM0fcieEt2wTDl/LtIwhB1W41ArDDsk/Ob59zIFSMqgEUyum463BmrvGKwV+dzcofunzx4o7Lxs4cXMUzHZCDgI3+H9nHHbYMICYMrNqw9+jw4iQtNrOoWLsFaZK/NGXpEWYjSv/7/e3Q== dcrlsn@marika"
      ];
    };
  };

  home-manager.users.${vars.user} = {
    home = {
      stateVersion = "25.11";
    };
    programs = {
      home-manager.enable = true;
    };
  };
}
