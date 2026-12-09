require_relative '../spec_helper'

describe "yarn2 examples" do
  # Example uses the pnp linker and pushes all dependencies in .yarn/cache.
  # No packages should be downloaded and buildcache is not used in this mode.
  it "pnp zero-install with should deploy successfully and not use the cache" do
    app = Hatchet::Runner.new("spec/fixtures/repos/yarn2-pnp-zero-install")
    app.deploy do |app|
      expect(clean_output(app.output)).to match(Regexp.new(<<~'REGEX'))
        remote: -----> Installing binaries
        remote:        engines\.node \(package\.json\):   unspecified
        remote:        engines\.npm \(package\.json\):    unspecified \(use default\)
        remote:        engines\.yarn \(package\.json\):   unspecified \(use default\)
        remote:        packageManager \(package\.json\): yarn@3\.1\.1
        remote:
        remote:  !     Yarn release script may conflict with "packageManager"
        remote:  !
        remote:  !     The package\.json file indicates the target version of Yarn to install with:
        remote:  !     - "packageManager": "yarn@3\.1\.1"
        remote:  !
        remote:  !     But the \.yarnrc\.yml configuration indicates a vendored release of Yarn should be used with:
        remote:  !     - yarnPath: "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:  !
        remote:  !     This will cause the buildpack to install yarn@3\.1\.1 but, when running Yarn commands, the vendored release
        remote:  !     at "\.yarn/releases/yarn-3\.1\.1\.cjs" will be executed instead\.
        remote:  !
        remote:  !     To ensure we install the version of Yarn you want, choose only one of the following actions:
        remote:  !     - Remove the "packageManager" field from package\.json
        remote:  !     - Remove the "yarnPath" configuration from \.yarnrc\.yml and delete the vendored release at "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:
        remote:        No Node\.js version specified, resolving current LTS version\.\.\.
        remote:        Downloading and installing node .+\.\.\.
        remote:        Validating checksum
        remote:        Using default npm version: .+
        remote:        Downloading and installing yarn \(1\.22\.x\)
        remote:        Using yarn .+
      REGEX
      expect(successful_body(app).strip).to eq("Hello from yarn2-pnp-zero-install")

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      expect(app.output).to include("yarn cache is checked into source control and cannot be cached")
      expect(successful_body(app).strip).to eq("Hello from yarn2-pnp-zero-install")
    end
  end

  # Example uses the pnp linker but does not push dependencies in .yarn/cache.
  # All packages will either be restored from buildcache or downloaded.
  it "pnp nonzero-install should deploy successfully and reuse the cache" do
    app = Hatchet::Runner.new("spec/fixtures/repos/yarn2-pnp-nonzero-install")
    app.deploy do |app|
      expect(clean_output(app.output)).to match(Regexp.new(<<~'REGEX'))
        remote: -----> Installing binaries
        remote:        engines\.node \(package\.json\):   unspecified
        remote:        engines\.npm \(package\.json\):    unspecified \(use default\)
        remote:        engines\.yarn \(package\.json\):   unspecified \(use default\)
        remote:        packageManager \(package\.json\): yarn@3\.1\.1
        remote:
        remote:  !     Yarn release script may conflict with "packageManager"
        remote:  !
        remote:  !     The package\.json file indicates the target version of Yarn to install with:
        remote:  !     - "packageManager": "yarn@3\.1\.1"
        remote:  !
        remote:  !     But the \.yarnrc\.yml configuration indicates a vendored release of Yarn should be used with:
        remote:  !     - yarnPath: "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:  !
        remote:  !     This will cause the buildpack to install yarn@3\.1\.1 but, when running Yarn commands, the vendored release
        remote:  !     at "\.yarn/releases/yarn-3\.1\.1\.cjs" will be executed instead\.
        remote:  !
        remote:  !     To ensure we install the version of Yarn you want, choose only one of the following actions:
        remote:  !     - Remove the "packageManager" field from package\.json
        remote:  !     - Remove the "yarnPath" configuration from \.yarnrc\.yml and delete the vendored release at "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:
        remote:        No Node\.js version specified, resolving current LTS version\.\.\.
        remote:        Downloading and installing node .+\.\.\.
        remote:        Validating checksum
        remote:        Using default npm version: .+
        remote:        Downloading and installing yarn \(1\.22\.x\)
        remote:        Using yarn .+
      REGEX
      expect(successful_body(app).strip).to eq("Hello from yarn2-pnp-nonzero-install")

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      expect(app.output).to include("Restoring cache")
      expect(app.output).to include("- yarn cache")
      expect(app.output).not_to include("- yarn cache (not cached - skipping)")
      expect(successful_body(app).strip).to eq("Hello from yarn2-pnp-nonzero-install")
    end
  end

  # Example uses the node-modules linker (e.g. node standard module resolution)
  # and pushes all dependencies in .yarn/cache. No packages should be downloaded
  # and buildcache is not used in this mode.
  it "node_modules zero install should deploy successfully and reuse the cache" do
    app = Hatchet::Runner.new("spec/fixtures/repos/yarn2-modules-zero-install")
    app.deploy do |app|
      expect(clean_output(app.output)).to match(Regexp.new(<<~'REGEX'))
        remote: -----> Installing binaries
        remote:        engines\.node \(package\.json\):   unspecified
        remote:        engines\.npm \(package\.json\):    unspecified \(use default\)
        remote:        engines\.yarn \(package\.json\):   unspecified \(use default\)
        remote:        packageManager \(package\.json\): yarn@3\.1\.1
        remote:
        remote:  !     Yarn release script may conflict with "packageManager"
        remote:  !
        remote:  !     The package\.json file indicates the target version of Yarn to install with:
        remote:  !     - "packageManager": "yarn@3\.1\.1"
        remote:  !
        remote:  !     But the \.yarnrc\.yml configuration indicates a vendored release of Yarn should be used with:
        remote:  !     - yarnPath: "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:  !
        remote:  !     This will cause the buildpack to install yarn@3\.1\.1 but, when running Yarn commands, the vendored release
        remote:  !     at "\.yarn/releases/yarn-3\.1\.1\.cjs" will be executed instead\.
        remote:  !
        remote:  !     To ensure we install the version of Yarn you want, choose only one of the following actions:
        remote:  !     - Remove the "packageManager" field from package\.json
        remote:  !     - Remove the "yarnPath" configuration from \.yarnrc\.yml and delete the vendored release at "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:
        remote:        No Node\.js version specified, resolving current LTS version\.\.\.
        remote:        Downloading and installing node .+\.\.\.
        remote:        Validating checksum
        remote:        Using default npm version: .+
        remote:        Downloading and installing yarn \(1\.22\.x\)
        remote:        Using yarn .+
      REGEX
      expect(successful_body(app).strip).to eq("Hello from yarn2-modules-zero-install")

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      expect(app.output).to include("yarn cache is checked into source control and cannot be cached")
      expect(successful_body(app).strip).to eq("Hello from yarn2-modules-zero-install")
    end
  end

  # Example uses the node-modules linker (e.g. node standard module resolution)
  # and does not push dependencies in .yarn/cache. All packages will either be
  # restored from the buildcache or downloaded.
  it "node_modules nonzero install should deploy successfully and reuse the cache" do
    app = Hatchet::Runner.new("spec/fixtures/repos/yarn2-modules-nonzero-install")
    app.deploy do |app|
      expect(clean_output(app.output)).to match(Regexp.new(<<~'REGEX'))
        remote: -----> Installing binaries
        remote:        engines\.node \(package\.json\):   unspecified
        remote:        engines\.npm \(package\.json\):    unspecified \(use default\)
        remote:        engines\.yarn \(package\.json\):   unspecified \(use default\)
        remote:        packageManager \(package\.json\): yarn@3\.1\.1
        remote:
        remote:  !     Yarn release script may conflict with "packageManager"
        remote:  !
        remote:  !     The package\.json file indicates the target version of Yarn to install with:
        remote:  !     - "packageManager": "yarn@3\.1\.1"
        remote:  !
        remote:  !     But the \.yarnrc\.yml configuration indicates a vendored release of Yarn should be used with:
        remote:  !     - yarnPath: "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:  !
        remote:  !     This will cause the buildpack to install yarn@3\.1\.1 but, when running Yarn commands, the vendored release
        remote:  !     at "\.yarn/releases/yarn-3\.1\.1\.cjs" will be executed instead\.
        remote:  !
        remote:  !     To ensure we install the version of Yarn you want, choose only one of the following actions:
        remote:  !     - Remove the "packageManager" field from package\.json
        remote:  !     - Remove the "yarnPath" configuration from \.yarnrc\.yml and delete the vendored release at "\.yarn/releases/yarn-3\.1\.1\.cjs"
        remote:
        remote:        No Node\.js version specified, resolving current LTS version\.\.\.
        remote:        Downloading and installing node .+\.\.\.
        remote:        Validating checksum
        remote:        Using default npm version: .+
        remote:        Downloading and installing yarn \(1\.22\.x\)
        remote:        Using yarn .+
      REGEX
      expect(successful_body(app).strip).to eq("Hello from yarn2-modules-nonzero-install")

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      expect(app.output).to include("Restoring cache")
      expect(app.output).to include("- yarn cache")
      expect(app.output).not_to include("- yarn cache (not cached - skipping)")
      expect(successful_body(app).strip).to eq("Hello from yarn2-modules-nonzero-install")
    end
  end

  # Example uses the node-modules linker and does not push dependencies in .yarn/cache. Apps built by
  # v380 (the last release without the Yarn mirror) have no mirror in the build cache, so the first
  # build with this buildpack downloads all packages and the next one restores them from the mirror.
  it "node_modules nonzero install should populate the yarn cache after upgrading the buildpack" do
    app = Hatchet::Runner.new("spec/fixtures/repos/yarn4-modules-nonzero-install", buildpacks: ["https://github.com/heroku/heroku-buildpack-nodejs#v380"])
    app.deploy do |app|
      expect(successful_body(app).strip).to eq("Hello from yarn4-modules-nonzero-install")

      app.api_rate_limit.call.buildpack_installation.update(app.name, updates: [{ buildpack: Hatchet::App.default_buildpack }])
      run!('git commit --allow-empty -m "deploy with this buildpack"')
      app.push!

      expect(app.output).to include("Restoring cache")
      expect(app.output).to include("- yarn cache (not cached - skipping)")
      expect(successful_body(app).strip).to eq("Hello from yarn4-modules-nonzero-install")

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      expect(app.output).to include("- yarn cache")
      expect(app.output).not_to include("- yarn cache (not cached - skipping)")
      expect(successful_body(app).strip).to eq("Hello from yarn4-modules-nonzero-install")
    end
  end

  # Example uses the pnp linker and does not push dependencies in .yarn/cache. Archives Plug'n'Play
  # doesn't load at runtime are removed from the slug, so the app has to boot without them, both
  # after the first build with this buildpack and after a build that restores the Yarn mirror.
  it "pnp nonzero install should boot without unused cache archives after upgrading the buildpack" do
    app = Hatchet::Runner.new("spec/fixtures/repos/yarn4-pnp-nonzero-install", buildpacks: ["https://github.com/heroku/heroku-buildpack-nodejs#v380"])
    app.deploy do |app|
      # v380 installs Yarn 4 dependencies into Yarn's global cache, outside the slug, so the app
      # can't boot until it's deployed with this buildpack.
      app.api_rate_limit.call.buildpack_installation.update(app.name, updates: [{ buildpack: Hatchet::App.default_buildpack }])
      run!('git commit --allow-empty -m "deploy with this buildpack"')
      app.push!

      expect(app.output).to include("- yarn cache (not cached - skipping)")
      expect(app.output).to include("Removed 3 package archives from the Yarn cache that aren't needed at runtime")
      expect(successful_body(app).strip).to eq("Hello from yarn4-pnp-nonzero-install")

      run!('git commit --allow-empty -m "deploy again to test cache reuse"')
      app.push!

      expect(app.output).not_to include("- yarn cache (not cached - skipping)")
      expect(app.output).to include("Removed 3 package archives from the Yarn cache that aren't needed at runtime")
      expect(successful_body(app).strip).to eq("Hello from yarn4-pnp-nonzero-install")
    end
  end
end
