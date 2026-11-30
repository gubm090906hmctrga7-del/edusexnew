import puppeteer from 'puppeteer-core';
import { pathToFileURL } from 'url';
const [,, src, out, w='1200', h='400'] = process.argv;
const b = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe', headless: true });
const p = await b.newPage(); await p.setViewport({ width:+w, height:+h });
await p.goto(pathToFileURL(src).href); await p.screenshot({ path: out, omitBackground: true });
await b.close();
