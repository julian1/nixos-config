

  # ok. symbolically linking /etc/configuration.nix into ./nodes.  screws up all the paths.
  # so we kind of have to copy ./nodes/zephyrus  to the top-level configuration.nix


set -e -x

cp nodes/zephyrus2.nix                          ./configuration.nix ; 

nixos-rebuild  switch;



#ln -s nodes/zephyrus.nix                          ./configuration.nix ; 
# ln -s nodes/zephyrus-hardware-configuration.nix   ./hardware-configuration.nix ; 

