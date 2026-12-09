require_relative "../spec_helper"

describe "Multi-buildpack pnpm" do
  it "exports pnpm store-dir for subsequent buildpacks" do
    buildpacks = [
      :default,
      "heroku/ruby"
    ]
    Hatchet::Runner.new("spec/fixtures/repos/multi-buildpack-pnpm-rails", buildpacks: buildpacks, stack: "heroku-24").deploy do |app|
      output = clean_output(app.output)
      expect(output).not_to include("ERR_PNPM_ABORTED_REMOVE_MODULES_DIR_NO_TTY")
      expect(output).to match(/npm_config_store_dir=/)
    end
  end
end

describe "Multi-buildpack Yarn 4" do
  # cssbundling-rails runs `yarn install` again during `assets:precompile`, after this buildpack has
  # pruned devDependencies and cleaned up, so it must install from the exported Yarn mirror.
  it "exports the Yarn mirror for subsequent buildpacks and reuses it" do
    buildpacks = [
      :default,
      "heroku/ruby"
    ]
    Hatchet::Runner.new("spec/fixtures/repos/multi-buildpack-yarn4-rails", buildpacks: buildpacks, stack: "heroku-24").deploy do |app|
      output = clean_output(app.output)
      expect(output).to include("YARN_ENABLE_MIRROR=true")
      expect(output).to match(%r{YARN_GLOBAL_FOLDER=.*/layers/heroku_nodejs/yarn_mirror$})

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      output = clean_output(app.output)
      expect(output).to include("Restoring cache")
      expect(output).to include("- yarn cache")
      expect(output).not_to include("- yarn cache (not cached - skipping)")
      expect(output).to match(%r{YARN_GLOBAL_FOLDER=.*/layers/heroku_nodejs/yarn_mirror$})
    end
  end
end

describe "Multi-buildpack Yarn 1" do
  it "exports the Yarn cache folder for subsequent buildpacks and reuses the cache" do
    buildpacks = [
      :default,
      "heroku/ruby"
    ]
    Hatchet::Runner.new("spec/fixtures/repos/multi-buildpack-yarn-rails", buildpacks: buildpacks, stack: "heroku-24").deploy do |app|
      output = clean_output(app.output)
      expect(output).to match(%r{YARN_CACHE_FOLDER=.*/layers/heroku_nodejs/yarn_cache$})

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      output = clean_output(app.output)
      expect(output).to include("Restoring cache")
      expect(output).to include("- yarn cache")
      expect(output).not_to include("- yarn cache (not cached - skipping)")
      expect(output).to match(%r{YARN_CACHE_FOLDER=.*/layers/heroku_nodejs/yarn_cache$})
    end
  end
end
