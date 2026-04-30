// 华夏手册 - 全局常量定义

// 板块类型枚举
export enum CategoryType {
  POETRY = 'poetry',
  SOLAR_TERM = 'solar_term',
  CUSTOM = 'custom',
  ETIQUETTE = 'etiquette',
  HERITAGE = 'heritage',
  COLOR = 'color'
}

// 板块显示信息
export interface CategoryInfo {
  type: CategoryType
  name: string
  icon: string
  color: string
  desc: string
}

export const CATEGORIES: CategoryInfo[] = [
  { type: CategoryType.POETRY, name: '诗词', icon: '📖', color: '#C04851', desc: '唐诗宋词元曲，千年风雅' },
  { type: CategoryType.SOLAR_TERM, name: '节气', icon: '🌿', color: '#2E5C8A', desc: '二十四节气，天人合一' },
  { type: CategoryType.CUSTOM, name: '习俗', icon: '🏮', color: '#B7410E', desc: '婚丧嫁娶，节庆民俗' },
  { type: CategoryType.ETIQUETTE, name: '礼仪', icon: '🙏', color: '#6B4C9A', desc: '五礼之仪，文质彬彬' },
  { type: CategoryType.HERITAGE, name: '非遗', icon: '🎭', color: '#8B6914', desc: '匠心传承，活态保护' },
  { type: CategoryType.COLOR, name: '传统色', icon: '🎨', color: '#2E8B57', desc: '五色之美，东方韵味' }
]

// 朝代列表
export const DYNASTIES = ['先秦', '秦汉', '魏晋', '南北朝', '唐', '宋', '元', '明', '清']

// 诗词主题标签
export const POETRY_TAGS = ['送别', '思乡', '边塞', '田园', '咏物', '爱情', '哲理', '山水', '战争', '节日']

// 传统色色系分类
export const COLOR_CATEGORIES = ['红', '橙', '黄', '绿', '蓝', '紫', '黑', '白', '灰']

// 非遗分类
export const HERITAGE_CATEGORIES = [
  '民间文学', '传统音乐', '传统舞蹈', '传统戏剧', '曲艺',
  '传统体育', '传统美术', '传统技艺', '传统医药', '民俗'
]

// 圆角
export const BORDER_RADIUS = 12

// 动画时长
export const ANIM_DURATION = {
  PAGE_TRANSITION: 300,
  CARD_FLIP: 400,
  CHAR_APPEAR: 50,
  INK_SPREAD: 800,
  COLOR_FLOW: 2000
}
