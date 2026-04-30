// 华夏手册 - 卡片动画工具

import { ANIM_DURATION } from '../constants/Constants'

// 卡片交互动画参数
export const CardAnimConfig = {
  // 点击缩放
  SCALE_PRESSED: 0.96,
  SCALE_NORMAL: 1.0,
  SCALE_DURATION: ANIM_DURATION.CARD_FLIP,
  // 入场动画
  FADE_INITIAL: 0,
  FADE_FINAL: 1,
  TRANSLATE_INITIAL: 30,
  TRANSLATE_FINAL: 0,
  STAGGER_DELAY: 50, // 交错延迟 ms
  ENTRY_DURATION: 400,
}
