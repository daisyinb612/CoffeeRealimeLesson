import { connectDeviceVideo } from './player.js';

const requestedDevice = new URLSearchParams(location.search).get('device');
const device = requestedDevice === '0935' ? '0935' : '0321';
const title = `Rokid ${device} 直播`;
document.title = title;
document.querySelector('#watch-title').textContent = title;
document.querySelector('#watch-reconnect').onclick = () => connectDeviceVideo(device);
connectDeviceVideo(device);
