# Steam

[![CI](https://github.com/dahogenelst/steam/actions/workflows/ci.yml/badge.svg)](https://github.com/dahogenelst/steam/actions/workflows/ci.yml)

> **Modernized fork** of [locomotivecms/steam](https://github.com/locomotivecms/steam), one of the LocomotiveCMS gems
> kept up to date under [dahogenelst](https://github.com/dahogenelst): Ruby 3.3+ (tested on 3.3 and 4.0), Liquid 5,
> haml 7, MongoDB 8. **Alpha** (2.0.0.alpha1): in development, not used in production yet.
> Not published on rubygems.org: use it from GitHub.

The rendering stack used by both Wagon and Engine. It includes:

- the rack stack to pages and already precompiled assets (through webpack, vite or other).
- the liquid drops/filters/tags libs to parse and render liquid templates.
- a Filesystem adapter which reads the source of a site written for Wagon.
- a MongoDB adapter which reads an existing site hosted by the Locomotive Engine.

**Note:** Steam passes all the specifications of both Wagon and Engine.

## Installation

```ruby
gem 'locomotivecms_steam', github: 'dahogenelst/steam', tag: 'v2.0.0.alpha1'
```

### Upgrading from 1.x

Steam renders with Liquid 5. A site that renders with Steam 1.x renders the same HTML (checked on a complex site),
but custom Ruby tags or filters written against the Liquid 4 internals may need the Liquid 5 API
(`render_to_output_buffer`, frozen parsed bodies, `Liquid::Environment.default.register_tag`).
`.liquid.haml` templates render with haml 7, with single attribute quotes as before.

## Usage

### Command line:

*Warning*: For now, Steam is not aimed to be run standalone. The following is just a proof of concept.

Display all the options:

```bash
steam --help
```

Render a local Wagon site:

```bash
steam --path=<PATH to a Wagon site>
```

Render a Engine site:

```bash
steam --database=<NAME of the MongoDB database used by the Engine> --assets-path=<PATH to the public folder of the Locomotive>
```

Once launched, open your browser

```bash
open localhost:8080
```

### Inside Engine / Wagon:

- Engine: [lib/locomotive/steam_adaptor.rb](https://github.com/dahogenelst/engine/blob/master/lib/locomotive/steam_adaptor.rb)
- Wagon: [lib/locomotive/wagon/commands/serve_command.rb](https://github.com/dahogenelst/wagon/blob/master/lib/locomotive/wagon/commands/serve_command.rb)

## TODO

see the list in the issues section.

## Contributing

1. Fork it ( https://github.com/dahogenelst/steam/fork )
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request

## Running the specs

The specs need a MongoDB on localhost:27017 with the sample site:

```bash
docker run -d --name steam-mongo -p 127.0.0.1:27017:27017 mongo:8.0
bundle exec rake    # seeds the sample site (mongodb:test:seed), then runs the specs
bundle exec rspec spec/unit/middlewares/locale_spec.rb
```

## License

Copyright (c) 2010-2024 NoCoffee. MIT Licensed, see MIT-LICENSE for details.
