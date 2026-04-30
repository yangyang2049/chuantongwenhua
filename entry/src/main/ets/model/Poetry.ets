// 华夏手册 - 诗词数据模型

export interface Annotation {
  word: string
  meaning: string
  position: number[] // [句索引, 字索引]
}

export interface Poetry {
  id: string
  title: string
  author: string
  dynasty: string
  content: string[]        // 逐句数组
  translation?: string     // 白话译文
  annotations: Annotation[]
  appreciation?: string    // 赏析
  tags: string[]           // 主题标签
  relatedIds: string[]     // 关联诗词
}
