/**
 * 控制中心粒子透明度档位。
 * API 23 没有 @kit.UIDesignKit 的 hdsMaterial（也就没有 MaterialLevel 透明度查询），
 * 固定沿用固件 NORMAL 档位 0.6。
 */
export class ParticleMaterial {
  static rate(): number {
    console.info('CCLab particle transparency unavailable on API 23; firmware NORMAL fallback, sliderRate=0.6');
    return 0.6;
  }
}
