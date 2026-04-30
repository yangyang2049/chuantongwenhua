// 华夏手册 - 传统色数据模型

export interface TraditionalColor {
  id: string
  name: string
  hex: string
  rgb: string
  origin?: string           // 名称出处
  meaning?: string          // 文化寓意
  category: string          // 色系
  solarTermId?: string      // 关联节气
}
