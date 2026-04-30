// 华夏手册 - 礼仪数据模型

export interface Etiquette {
  id: string
  name: string
  category: string          // 吉礼/凶礼/军礼/宾礼/嘉礼/日常礼仪
  description: string
  details?: string          // 详细说明
  steps?: string[]          // 步骤
  modernAdaptation?: string // 现代转化建议
  relatedIds: string[]
}
