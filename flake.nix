{
  inputs.nixpkgs = {
    type = "github";
    owner = "NixOS";
    repo = "nixpkgs";
    rev = "21808d22b1cda1898b71cf1a1beb524a97add2c4";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      ...
    }:
    let
      pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
      pythonPackages = pkgs.python3Packages;

      manim_fork = pythonPackages.buildPythonPackage rec {
        pname = "manim";
        version = "0.19.0";
        src = pkgs.fetchFromGitHub {
          owner = "behackl";
          repo = "manim";
          rev = "codemobject-fix-paragraph-lines";
          hash = "sha256-rxHB95EJP8n6nU7KegehNp2UTpbBVz/85b1fd1T9YJ4=";
        };

        format = "pyproject";
        build-system = [
          pythonPackages.hatchling
        ];

        buildInputs = [
          pythonPackages.hatchling
        ];

        propagatedBuildInputs = with pkgs; [
          pygments
          scipy
          pydub
          rich
          numpy
          pycairo
          ipython
          pillow
          click
          av
          beautifulsoup4
          cloup
          isosurfaces
          manimpango
          mapbox-earcut
          moderngl
          moderngl-window
          networkx
          screeninfo
          skia-pathops
          python312Packages.srt
          svgelements
          tqdm
          typing-extensions
          python312Packages.watchdog
        ];
      };

      manim_utils = pythonPackages.buildPythonPackage rec {
        pname = "manim_utils";
        version = "0.1.0";
        src = pkgs.fetchFromGitHub {
          owner = "Getting-to-One";
          repo = "manim_utils";
          rev = "main";
          hash = "sha256-OsIR+u+x8bVk86Ocugzl4waEnlV/k2KBuevcOAO0Yl8=";
        };
        doCheck = false;
        format = "pyproject";
        buildInputs = [
          pythonPackages.setuptools
        ];
        propagatedBuildInputs = [
          manim_fork
        ];
      };
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          python3
          manim_fork
          manim_utils
        ];
      };
    };
}
