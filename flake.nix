{
  nixConfig = {
    extra-substituters = [
      "https://pebble.cachix.org"
      "https://himmelblau.cachix.org"
    ];
    extra-trusted-public-keys = [
      "pebble.cachix.org-1:aTqwT2hR6lGggw/rPISRcHZctDv2iF7ewsVxf3Hq6ow="
      "himmelblau.cachix.org-1:yu8mq/NIBYsZHWzo4SOge97gpf02qugdZFT/JdRkswc="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    common = {
      url = "path:/home/mwardrop/Repositories/github/nixos";
      # url = "git+ssh://git@github.com/matthewwardrop/nixos.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microsoft-employee = {
      url = "path:/home/mwardrop/Repositories/github_microsoft/microsoft-loves-linux/nix";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    common,
    ...
  } @ inputs: {
    nixosConfigurations.frank = common.lib.mkHost {
      hostInputs = inputs;
      modules = [./configuration.nix];
    };
    formatter = common.formatter;
  };
}
