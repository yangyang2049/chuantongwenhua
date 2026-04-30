// 华夏手册 - 节气数据模型

export interface SolarTerm {
  id: string
  name: string
  date: string              // 大致日期描述
  threePeriods: string[]    // 三候
  customs: string[]         // 习俗
  foods: string[]           // 饮食
  farming?: string          // 农事
  poetryIds: string[]       // 关联诗词
  colorIds: string[]        // 关联传统色
  description: string       // 详细描述
  index: number             // 节气序号 0-23
}
