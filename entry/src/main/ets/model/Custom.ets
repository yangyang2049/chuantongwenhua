// 华夏手册 - 习俗数据模型

export interface Custom {
  id: string
  name: string
  category: string          // 节庆/人生礼仪/饮食文化/服饰文化
  description: string
  details?: string          // 详细说明
  steps?: string[]          // 步骤
  relatedIds: string[]      // 关联条目
}
