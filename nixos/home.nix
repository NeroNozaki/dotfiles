{ config, pkgs, inputs, ... }:

let
    dotfiles = ../config;
    create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
in
{
    # home.username = "nero";
    # home.homeDirectory = "/home/nero";
    home.stateVersion = "26.05";
    # programs.fish = {
    #     shellAliases = {
    #         btw = "echo I use nixos, btw";
    #     };
    # };

    xdg.configFile = builtins.mapAttrs (name: _: {
        source = create_symlink "${dotfiles}/${name}";
        recursive = true;
    }) (builtins.readDir dotfiles);

    home.packages = with pkgs; [
        nil
        nodejs
        nerd-fonts.recursive-mono
        nerd-fonts.lilex
    ];
}
