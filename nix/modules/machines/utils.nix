#: -----------------------------------------------------------------------------
#: [hapix -> modules -> machines -> utils]
#: -----------------------------------------------------------------------------
let
  home-dir = machine: user:
    if machine.system.isLinux
    then "/home/${user.userName}"
    else "/Users/${user.userName}";
in {
  yen.helpers.machines = {
    inherit
      home-dir
      ;
  };
}
