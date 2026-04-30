// 华夏手册 - 非遗数据模型

export interface Heritage {
  id: string
  name: string
  category: string          // 10大分类
  level: string             // 国家级/省级
  region?: string           // 所属地区
  description: string
  features?: string         // 技艺特征
  inheritor?: string        // 代表性传承人
  status?: string           // 保护现状
}
