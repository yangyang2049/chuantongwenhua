// 华夏手册 - 主题配置

// 亮色主题颜色
export const LightColors = {
  // 主色
  primary: '#2C2C2C',        // 墨色
  background: '#F5F0E8',     // 宣纸白
  surface: '#FFFFFF',        // 卡片白
  // 强调色
  accent: '#C04851',         // 朱砂红
  accentBlue: '#2E5C8A',     // 靛蓝
  // 文字
  textPrimary: '#2C2C2C',
  textSecondary: '#666666',
  textTertiary: '#999999',
  textOnAccent: '#FFFFFF',
  // 分割线
  divider: '#E8E0D0',
  // 卡片
  cardBg: '#FFFFFF',
  cardShadow: 'rgba(0,0,0,0.08)',
  // 渐变
  gradientStart: '#F5F0E8',
  gradientEnd: '#E8DFD0',
  // 搜索栏
  searchBg: '#EDE8DC',
  // Tab
  tabActive: '#C04851',
  tabInactive: '#999999',
  tabBg: '#F5F0E8',
}

// 暗色主题颜色
export const DarkColors = {
  primary: '#E8E0D0',
  background: '#1A1A1A',     // 墨黑
  surface: '#2A2A2A',
  accent: '#D4A84B',         // 金色
  accentBlue: '#5B8DBE',
  textPrimary: '#E8E0D0',
  textSecondary: '#AAAAAA',
  textTertiary: '#777777',
  textOnAccent: '#1A1A1A',
  divider: '#3A3A3A',
  cardBg: '#2A2A2A',
  cardShadow: 'rgba(0,0,0,0.3)',
  gradientStart: '#1A1A1A',
  gradientEnd: '#252525',
  searchBg: '#333333',
  tabActive: '#D4A84B',
  tabInactive: '#777777',
  tabBg: '#1A1A1A',
}

// 字体大小
export const FontSize = {
  hero: 28,
  title: 22,
  subtitle: 18,
  body: 16,
  caption: 14,
  small: 12,
  mini: 10,
}

// 间距
export const Spacing = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 20,
  xxl: 24,
  xxxl: 32,
}

// 获取当前主题色
export function getThemeColors(isDark: boolean) {
  return isDark ? DarkColors : LightColors
}
