{
  description = "Alliana's nix configurations";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://nix-community.cachix.org"
      "https://ab2m.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "ab2m.cachix.org-1:gQOvR3a+Ttk401dA5hf/i8LvwanRFrtt7TUc7u2/lto="
    ];
  };

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixpkgs-unstable";
    };
    # Nix modules for darwin
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    brew-nix = {
      url = "github:BatteredBunny/brew-nix";
      inputs.brew-api.follows = "brew-api";
    };
    brew-api = {
      url = "github:BatteredBunny/brew-api";
      flake = false;
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nixpkgs は揃えない．Nixvim は自分の lock の nixpkgs でしか検証されておらず，
    # 版がずれるとプラグインの module が合わなくなる
    nixvim.url = "github:nix-community/nixvim";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      brew-nix,
      nix-index-database,
      llm-agents,
      ...
    }@inputs:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};

      # 公開しないホスト（会社支給の Mac など）は別の private flake から lib.mkDarwin を呼んで組み立てる。
      # extraInputs はその flake 側の inputs で，モジュールからは inputs.<name> で参照できる
      mkDarwin =
        {
          host,
          user,
          darwinModules ? [ ],
          homeModules ? [ ],
          extraInputs ? { },
        }:
        let
          allInputs = inputs // extraInputs;
        in
        nix-darwin.lib.darwinSystem {
          specialArgs = {
            inputs = allInputs;
          };
          modules = [
            ./nix-darwin
            home-manager.darwinModules.home-manager
            {
              system.primaryUser = user;
              users.users.${user}.home = "/Users/${user}";

              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                # 既存のファイルとぶつかったら上書きせずに退避する
                backupFileExtension = "hm-backup";
                extraSpecialArgs = {
                  inputs = allInputs;
                  hostName = host;
                };
                sharedModules = [
                  nix-index-database.homeModules.default
                  inputs.catppuccin.homeModules.catppuccin
                ];
                users.${user}.imports = [ ./home-manager ] ++ homeModules;
              };
            }
          ]
          ++ darwinModules;
        };

      nixvimConfiguration = inputs.nixvim.lib.evalNixvim {
        inherit system;
        modules = [
          ./nixvim
          (
            { pkgs, lib, ... }:
            {
              nixpkgs.config.allowUnfree = true;
              _module.args.extraVimPlugins = import ./nixvim/pkgs/plugins.nix { inherit pkgs lib; };
            }
          )
        ];
      };
    in
    {
      formatter.${system} = pkgs.nixfmt;

      # Nixvim 版の Neovim（移行中）．`nix run .#nixvim` で，常用の nvim に触らずに試せる
      packages.${system}.nixvim = nixvimConfiguration.config.build.package;
      # 設定のエラー無しで起動できるかを確かめる
      checks.${system}.nixvim = nixvimConfiguration.config.build.test;

      lib = {
        inherit mkDarwin;
      };

      darwinConfigurations = {
        # marisa: M3 MacBook Air 13"
        marisa = mkDarwin {
          host = "marisa";
          user = "alliana";
          darwinModules = [ ./nix-darwin/hosts/marisa ];
          homeModules = [ ./home-manager/hosts/marisa ];
        };
      };

      devShells.${system}.default = pkgs.mkShellNoCC {
        packages = with pkgs; [
          lua-language-server
          vim-language-server
          yaml-language-server
          nil
        ];
      };
    };
}
