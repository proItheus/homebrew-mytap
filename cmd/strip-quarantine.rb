#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"

module Homebrew
  module Cmd
    class StripQuarantine < AbstractCommand
      BOILERPLATE = <<~'RUBY'
        postflight_steps do
          run "echo", args: ["Releasing #{token} from quarantine"], print_stdout: true
          run "/usr/bin/xattr", args: [
            "-dr",
            "com.apple.quarantine",
            "{{appdir}}/APP.app",
          ]
        end

        caveats do
          source = @cask.tap&.path&.join("Casks", "#{token}.rb")
          <<~EOS
            This cask strips the macOS quarantine attribute from the
            installed app, bypassing Gatekeeper. This poses a security
            risk — it should only be used if you trust the maintainer
            of the proitheus/mytap tap or have personally reviewed the
            cask source at:
              #{source || "the tap's Casks/#{token}.rb"}
          EOS
        end
      RUBY

      cmd_args do
        description <<~EOS
          Ensure all casks in the proitheus/mytap tap have quarantine-stripping
          postflight_steps and caveats blocks.

          With no argument, scans all casks in the tap.
          With a cask name argument, targets only that cask.
        EOS
        named_args :cask, max: 1
      end

      def run
        tap_dir = `brew --repository proitheus/mytap`.chomp
        casks_dir = File.join(tap_dir, "Casks")

        if args.named.any?
          target = args.named.first
          filepath = File.join(casks_dir, "#{target}.rb")
          odie "Cask not found: #{filepath}" unless File.exist?(filepath)

          apply_to(filepath, target, quiet: false)
        else
          updated = 0
          Dir.glob(File.join(casks_dir, "*.rb")).each do |filepath|
            next if File.basename(filepath).start_with?("_")

            token = File.basename(filepath, ".rb")
            updated += apply_to(filepath, token, quiet: true)
          end

          if updated.zero?
            puts "==> All casks already have quarantine handling"
          else
            puts "==> Updated #{updated} cask(s)"
          end
        end
      end

      private

      def apply_to(filepath, token, quiet: true)
        content = File.read(filepath)
        app = app_from(content, token)

        if content.include?("com.apple.quarantine")
          puts "==> #{token} already has quarantine handling" unless quiet
          return 0
        end

        indent = detect_indent(content)
        boilerplate = BOILERPLATE
                      .sub("\#{token}", token)
                      .sub("APP.app", app)
                      .gsub(/^/, indent)
                      .gsub(/[[:blank:]]+\n/, "\n")

        content.sub!(/\nend\s*\z/, "\n#{boilerplate.chomp}\nend\n")
        File.write(filepath, content)
        puts "==> Injected quarantine-stripping into #{token}"
        1
      end

      def app_from(content, token)
        match = content.match(/^[ \t]*app(?:[ \t]+(['"])(.*?)\1)?(?:[ \t]*,[^\n]*)?(?:[ \t]+#.*)?[ \t]*$/)
        odie "Cask #{token} is missing an app stanza" unless match

        app = match[2]
        odie "Cask #{token} has an empty app stanza" if app.blank?

        app
      end

      def detect_indent(content)
        content.scan(/^  (?:version|sha256|url|name|desc|homepage|app|suite|pkg|binary|zap|depends_on)\b/)
               .first
               &.then { |m| m[/([[:blank:]]*)/] } || "  "
      end
    end
  end
end
