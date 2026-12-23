# frozen_string_literal: true

require "cgi"
require "json"
require "yaml"

base = ENV["BASE_PATH"].to_s
base = YAML.load_file("_config.yml").fetch("baseurl", "") if ENV["GITHUB_EVENT_NAME"] == "pull_request" || !ENV.key?("BASE_PATH")
base = base.delete_suffix("/")

Dir.chdir("_site") do
  css = File.read("css/main.css")
  abort "CSS incompleto" unless css.include?(".post-list") && css.include?(".skip-link")
  JSON.parse(File.read("css/main.css.map"))
  home = File.read("index.html")
  abort "Cards sem links" unless home.include?('class="post-link"')

  pages = Dir.glob("**/*.html")
  pages.each do |path|
    html = File.read(path)
    abort "Navegação incompleta em #{path}" unless html.include?('href="#conteudo"') && html.include?('<main id="conteudo"')
    abort "CSS ausente em #{path}" unless html.include?(%Q(href="#{base}/css/main.css"))
  end

  # GitHub Pages também resolve links sem a extensão .html.
  links = home.scan(/<a [^>]*href="([^"]+)"/).flatten
  links.each do |href|
    next unless href.start_with?("#{base}/")

    path = CGI.unescapeURIComponent(href.delete_prefix("#{base}/").split("#").first.to_s)
    next if File.file?(path) || File.file?("#{path}.html") || File.file?(File.join(".", path, "index.html"))

    abort "Destino ausente na página inicial: #{href}"
  end

  puts "#{pages.length} páginas verificadas."
end
