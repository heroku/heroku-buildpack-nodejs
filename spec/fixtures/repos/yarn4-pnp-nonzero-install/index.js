// Each package loads from a different place under Plug'n'Play: debug is a virtual package (it has
// an optional peer dependency), depd is unplugged, and resolve is patched by Yarn.
require("debug");
require("depd");
require("resolve");

const http = require("http");
const port = process.env["PORT"] || 3000;

http
  .createServer((_req, res) => {
    res.end("Hello from yarn4-pnp-nonzero-install");
  })
  .listen(port, () => {
    console.log(`yarn4-pnp-nonzero-install listening on ${port}`);
  });
