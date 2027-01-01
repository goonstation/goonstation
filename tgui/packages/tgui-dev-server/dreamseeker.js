/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { exec } from 'node:child_process';
import { promisify } from 'node:util';

import axios from 'axios';

import { createLogger } from './logging.js';

const logger = createLogger('dreamseeker');

const instanceByPid = new Map();

export class DreamSeeker {
  /**
   * @param {number} pid
   * @param {string} addr
   */
  constructor(pid, addr) {
    /** @type {number} */
    this.pid = pid;
    /** @type {string} */
    this.addr = addr;
    /** @type {import('axios').AxiosInstance} */
    this.client = axios.create({
      baseURL: `http://${addr}`,
    });
  }

  /**
   * @param {Object} params
   * @returns {Promise<Response>}
   */
  topic(params = {}) {
    const query = Object.keys(params)
      .map(
        (key) =>
          encodeURIComponent(key) + '=' + encodeURIComponent(params[key]),
      )
      .join('&');
    logger.log(
      `topic call at ${this.client.defaults.baseURL}/dummy.htm?${query}`,
    );
    return this.client.get('/dummy.htm?' + query);
  }

  /**
   * @param {number[]} pids
   * @returns {Promise<DreamSeeker[]>}
   */
  static async getInstancesByPids(pids) {
    // Wine PIDs don't match Linux ones
    if (process.platform === 'linux') {
      return DreamSeeker.getWineInstances();
    }

    /** @type {DreamSeeker[]} */
    const instances = [];
    /** @type {number[]} */
    const pidsToResolve = [];

    for (let pid of pids) {
      const instance = instanceByPid.get(pid);
      if (instance) {
        instances.push(instance);
      } else {
        pidsToResolve.push(pid);
      }
    }

    if (pidsToResolve.length === 0) {
      return instances;
    }

    const command =
      'netstat -ano | findstr TCP | findstr 0.0.0.0:0 | findstr /V ":8086"'; // |GOONSTATION-CHANGE| Blacklist 8086 as tracy uses that port [516 TODO] Verify diff still needed

    try {
      const { stdout } = await promisify(exec)(command, {
        // Max buffer of 1MB (default is 200KB)
        maxBuffer: 1024 * 1024,
      });

      // Line format:
      // proto addr mask mode pid
      const entries = [];
      const lines = stdout.split('\r\n');

      for (let line of lines) {
        const words = line.match(/\S+/g);
        if (!words || words.length === 0) {
          continue;
        }
        const entry = {
          addr: words[1],
          pid: parseInt(words[4], 10),
        };
        if (pidsToResolve.includes(entry.pid)) {
          entries.push(entry);
        }
      }

      const len = entries.length;
      logger.log('found', len, plural('instance', len));
      for (let entry of entries) {
        const { pid, addr } = entry;
        const instance = new DreamSeeker(pid, addr);
        instances.push(instance);
        instanceByPid.set(pid, instance);
      }
    } catch (err) {
      if (err.code === 'ERR_CHILD_PROCESS_STDIO_MAXBUFFER') {
        logger.error(err.message, err.code);
      } else {
        logger.error(err);
      }
      return [];
    }
    return instances;
  }

  /**
   * @returns {Promise<DreamSeeker[]>}
   */
  static async getWineInstances() {
    try {
      const { stdout } = await promisify(exec)('ss -tlnp');

      const instances = stdout
        .split('\n')
        .filter((line) => /"(wineserver|dreamseeker\.exe)"/.test(line))
        .map((line) => {
          const port = line.split(/\s+/)[3].split(':').pop();
          return new DreamSeeker(0, `127.0.0.1:${port}`);
        });

      logger.log('found', instances.length, 'Wine ports');
      return instances;
    } catch (err) {
      logger.error(err);
      return [];
    }
  }
}

function plural(word, n) {
  return n !== 1 ? word + 's' : word;
}
