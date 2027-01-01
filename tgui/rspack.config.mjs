/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */
import { createRequire } from 'node:module';

import { defineConfig } from '@rspack/cli';
import { rspack } from '@rspack/core';
import path from 'path';
import { fileURLToPath } from 'url';

// |GOONSTATION-CHANGE| secret interfaces
import {
  addSecretInterfaceEntries,
  SecretBundleStoragePlugin,
  SecretInterfaceSyncPlugin,
} from './rspack.config-secret.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const require = createRequire(import.meta.url);

const createStats = (verbose) => ({
  assets: verbose,
  excludeAssets: [/^secret-.*\.bundle\.js$/i], // |GOONSTATION-CHANGE| secret interfaces
  builtAt: verbose,
  cached: false,
  children: false,
  chunks: false,
  colors: true,
  entrypoints: false, // |GOONSTATION-CHANGE| secret interfaces
  hash: false,
  // Rspack's build-dependency resolver has no PnP support, so it warns on every bare import
  logging: 'error',
  modules: false,
  performance: false,
  timings: verbose,
  version: verbose,
});

export default (env = {}, argv) => {
  const mode = argv.mode || 'production';
  const bench = env.TGUI_BENCH;
  const rsdoctor = env.RSDOCTOR || process.env.RSDOCTOR;

  /** @type {import('@rspack/core').Configuration} */
  const config = defineConfig({
    cache: {
      type: 'persistent',
      // Package imports can't be tracked under PnP
      buildDependencies: [path.resolve(__dirname, 'yarn.lock')],
      storage: {
        type: 'filesystem',
        directory: path.resolve(__dirname, '.yarn/rspack'),
      },
    },
    mode: mode === 'production' ? 'production' : 'development',
    context: path.resolve(__dirname),
    target: [
      'web',
      'browserslist:last 5 Edge versions',
      'browserslist:last 6 Chrome versions',
    ],
    entry: {
      tgui: ['./packages/tgui'],
      // 'tgui-say': ['./packages/tgui-say'], // |GOONSTATION-CHANGE| Not used by us yet
    },
    output: {
      path: argv.useTmpFolder
        ? path.resolve(__dirname, '../browserassets/src/tgui/.tmp') // |GOONSTATION-CHANGE| ('./public/.tmp') -> ('../browserassets/src/tgui/.tmp')
        : path.resolve(__dirname, '../browserassets/src/tgui'), // |GOONSTATION-CHANGE| ('./public') -> ('../browserassets/src/tgui')
      filename: '[name].bundle.js',
      chunkFilename: '[name].bundle.js',
      chunkLoadTimeout: 15000,
      publicPath: '/',
      assetModuleFilename: '[name][ext]',
    },
    resolve: {
      pnp: true,
      extensions: ['.tsx', '.ts', '.js', '.jsx'],
      alias: {}, // |GOONSTATION-CHANGE| No aliases for us, as we don't bounce outside of tgui often (yet)
    },
    module: {
      rules: [
        {
          test: /\.([tj]s(x)?|cjs)$/,
          use: [
            {
              loader: 'builtin:swc-loader',
              options: {
                jsc: {
                  parser: {
                    syntax: 'typescript',
                    tsx: true,
                  },
                  transform: {
                    react: {
                      runtime: 'automatic',
                    },
                  },
                },
              },
            },
          ],
          type: 'javascript/auto',
        },
        {
          test: /\.(s)?css$/,
          use: [
            {
              loader: require.resolve('sass-loader'),
              options: {
                api: 'modern-compiler',
                implementation: 'sass-embedded',
              },
            },
          ],
          type: 'css',
        },
        {
          test: /\.(png|jpg)$/,
          oneOf: [
            {
              issuer: /\.(s)?css$/,
              type: 'asset/inline',
            },
            {
              use: [
                {
                  loader: 'url-loader',
                  options: {
                    esModule: false,
                    outputPath: 'assets/',
                    publicPath: '/assets/',
                  },
                },
              ],
            },
          ],
        },
        {
          test: /\.svg$/,
          oneOf: [
            {
              issuer: /\.(s)?css$/,
              type: 'asset/inline',
              generator: {
                dataUrl: (content) => {
                  const normalized = content.toString().replace(/\r\n/g, '\n');
                  return `data:image/svg+xml;base64,${Buffer.from(normalized).toString('base64')}`;
                },
              },
            },
            {
              type: 'asset/resource',
              generator: {
                filename: 'assets/[name][ext]',
              },
            },
          ],
        },
      ],
    },
    optimization: {
      emitOnErrors: false,
      // |GOONSTATION-CHANGE| Define `process.env.NODE_ENV` from build mode.
      // Keeps React's JSX runtime in sync with Rspack.
      nodeEnv: env.NODE_ENV || mode,
    },
    performance: {
      hints: false,
    },
    devtool: false,

    stats: createStats(true),
    plugins: [
      new rspack.EnvironmentPlugin({
        // |GOONSTATION-CHANGE| NODE_ENV comes from `optimization.nodeEnv`.
        WEBPACK_HMR_ENABLED: env.WEBPACK_HMR_ENABLED || argv.hot || false,
        DEV_SERVER_IP: env.DEV_SERVER_IP || null,
      }),
      new rspack.IgnorePlugin({
        resourceRegExp: /\.test\.tsx?$/,
        contextRegExp: /__mocks__/,
      }),
      new SecretInterfaceSyncPlugin(), // |GOONSTATION-ADD| secret interfaces
      new SecretBundleStoragePlugin(), // |GOONSTATION-ADD| secret interfaces
    ],
  });

  addSecretInterfaceEntries(config); // |GOONSTATION-ADD| secret interface entrypoints

  if (rsdoctor) {
    const { RsdoctorRspackPlugin } = require('@rsdoctor/rspack-plugin');

    config.plugins.push(new RsdoctorRspackPlugin());
  }

  if (bench) {
    config.entry = {
      'tgui-bench': ['./packages/tgui-bench/entrypoint'],
    };
  }

  // Production build specific options
  if (mode === 'production') {
    // Exclude debug modules in production by stubbing the main entry point
    config.plugins.push(
      new rspack.NormalModuleReplacementPlugin(
        /[\\/]debug[\\/]index\.ts$/,
        path.resolve(__dirname, 'packages/tgui/debug/index-production.ts'),
      ),
      // no sourceMappingURL: the game hands out map urls, only on servers with a CDN
      // |GOONSTATION-CHANGE| public bundle only, secret chunks must never get a map
      new rspack.SourceMapDevToolPlugin({
        test: /^tgui\.bundle\.js$/,
        filename: '[file].map',
        append: false,
        noSources: true,
      }),
    );
  }

  // Development build specific options
  if (mode !== 'production') {
    config.devtool = 'cheap-module-source-map';
  }

  // Development server specific options
  if (argv.devServer) {
    config.stats = createStats(false);
    config.devServer = {
      client: {
        logging: 'none',
        progress: false,
      },
    };
  }

  return config;
};
