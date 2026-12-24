{ pkgs, config, ... }:

let
  root = config.devenv.root;
in
{
  languages.ruby = {
    enable = true;
    package = pkgs.ruby_3_4;
  };

  languages.javascript = {
    enable = true;
    package = pkgs.nodejs;
  };

  tasks = {
    "site:gems" = {
      description = "Install the gems in Gemfile";
      exec = "bundle install";
      status = "bundle check";
      cwd = root;
    };

    "pdf:chrome" = {
      description = "Install the Chrome that md-to-pdf renders with";
      exec = "corepack npx puppeteer browsers install chrome";
      cwd = root;
    };

    "pdf:build" = {
      description = "Render tietosuojaseloste.md to tietosuojaseloste.pdf";
      exec = "corepack npx md-to-pdf -- tietosuojaseloste.md";
      status = "test tietosuojaseloste.pdf -nt tietosuojaseloste.md";
      after = [ "pdf:chrome" ];
      cwd = root;
    };

    "site:build" = {
      description = "Build the site, with the PDF, into build/";
      exec = "bundle exec jekyll build";
      after = [
        "site:gems"
        "pdf:build"
      ];
      cwd = root;
    };
  };

  processes.jekyll = {
    exec = "bundle exec jekyll serve --port ${toString config.processes.jekyll.ports.http.value}";
    ports.http.allocate = 4000;
    after = [ "site:gems" ];
    cwd = root;
  };
}
