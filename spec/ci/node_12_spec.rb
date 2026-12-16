require_relative '../spec_helper'

describe "Hello World for Node v12.x" do
  context "a single-process Node v12.x app" do
    let(:app) {
      Hatchet::Runner.new("spec/fixtures/repos/node-12")
    }

    it "should deploy successfully with EOL warning" do
      app.deploy do |app|
        expect(clean_output(app.output)).to include(<<~OUTPUT)
          remote: -----> Installing binaries
          remote:        engines.node (package.json):   12.x
          remote:        engines.npm (package.json):    unspecified (use default)
          remote:
          remote:        Resolving node version 12.x...
          remote:
          remote:  !     Node.js 12.22.12 is now End-of-Life (EOL). It no longer receives security
          remote:  !     updates, bug fixes, or support from the Node.js project and is no longer
          remote:  !     supported on Heroku.
          remote:  !
          remote:  !     In a future buildpack release, this warning will become a build error. When
          remote:  !     that happens, a temporary config var will be available to keep builds working
          remote:  !     until an announced end date, after which support will be removed completely.
          remote:  !     Please upgrade to a supported version as soon as possible.
          remote:  !
          remote:  !     https://devcenter.heroku.com/articles/nodejs-support#supported-node-js-versions
          remote:
          remote:        Downloading and installing node 12.22.12...
          remote:        Validating checksum
          remote:        Using default npm version: 6.14.16
        OUTPUT
        expect(successful_body(app).strip).to eq("Hello, world!")
      end
    end

  end
end
