require_relative '../spec_helper'

describe "Hello World for Node v25.x" do
  context "a single-process Node v25.x app" do
    let(:app) {
      Hatchet::Runner.new("spec/fixtures/repos/node-25")
    }

    it "should deploy successfully with EOL warning" do
      app.deploy do |app|
        expect(clean_output(app.output)).to include(<<~OUTPUT)
          remote: -----> Installing binaries
          remote:        engines.node (package.json):   25.x
          remote:        engines.npm (package.json):    unspecified (use default)
          remote:
          remote:        Resolving node version 25.x...
          remote:
          remote:  !     Node.js 25.9.0 is now End-of-Life (EOL). It no longer receives security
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
          remote:        Downloading and installing node 25.9.0...
          remote:        Validating checksum
          remote:        Using default npm version: 11.12.1
        OUTPUT
        expect(successful_body(app).strip).to eq("Hello, world!")
      end
    end
  end
end
