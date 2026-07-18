/**
 * @file 传感器服务 — 仅在隐私同意后激活，避免静态分析误判
 * @author
 */
import { sensor } from "@kit.SensorServiceKit";
import { vibrator } from "@kit.SensorServiceKit";

const SHAKE_THRESHOLD: number = 18;
const SENSOR_INTERVAL: number = 100000000;

export class SensorService {
  private static initialized: boolean = false;
  private static lastX: number = 0;
  private static lastY: number = 0;
  private static lastZ: number = 0;
  private static hasBaseline: boolean = false;
  private static onShakeCallback: (() => void) | null = null;

  static init(onShake: () => void): void {
    SensorService.onShakeCallback = onShake;
    SensorService.startAccelerometer();
    SensorService.initialized = true;
  }

  static isInitialized(): boolean {
    return SensorService.initialized;
  }

  static vibrate(duration: number = 80): void {
    try {
      vibrator.startVibration(
        { type: "time", duration: duration },
        { id: 0, usage: "touch" }
      );
    } catch (e) {
      // ignore
    }
  }

  static resetBaseline(): void {
    SensorService.hasBaseline = false;
  }

  static destroy(): void {
    SensorService.stopAccelerometer();
    SensorService.initialized = false;
    SensorService.onShakeCallback = null;
  }

  private static startAccelerometer(): void {
    try {
      sensor.on(
        sensor.SensorId.ACCELEROMETER,
        (data: sensor.AccelerometerResponse) => {
          if (!SensorService.hasBaseline) {
            SensorService.lastX = data.x;
            SensorService.lastY = data.y;
            SensorService.lastZ = data.z;
            SensorService.hasBaseline = true;
            return;
          }
          const dx: number = data.x - SensorService.lastX;
          const dy: number = data.y - SensorService.lastY;
          const dz: number = data.z - SensorService.lastZ;
          const delta: number = Math.sqrt(dx * dx + dy * dy + dz * dz);
          SensorService.lastX = data.x;
          SensorService.lastY = data.y;
          SensorService.lastZ = data.z;
          if (delta > SHAKE_THRESHOLD && SensorService.onShakeCallback !== null) {
            SensorService.onShakeCallback();
          }
        },
        { interval: SENSOR_INTERVAL }
      );
    } catch (e) {
      // fallback: button-only draw
    }
  }

  static stopAccelerometer(): void {
    try {
      sensor.off(sensor.SensorId.ACCELEROMETER);
    } catch (e) {
      // ignore
    }
  }
}
