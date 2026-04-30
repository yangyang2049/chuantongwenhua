// 华夏手册 - 数据仓库，统一管理所有JSON数据

import { Poetry } from '../model/Poetry'
import { SolarTerm } from '../model/SolarTerm'
import { Custom } from '../model/Custom'
import { Etiquette } from '../model/Etiquette'
import { Heritage } from '../model/Heritage'
import { TraditionalColor } from '../model/TraditionalColor'
import { ResourceUtil } from '../common/utils/ResourceUtil'
import { CategoryType } from '../common/constants/Constants'

// 通用条目，用于搜索和列表展示
export interface CommonItem {
  id: string
  title: string
  subtitle: string
  category: CategoryType
  extra?: string
}

class DataRepository {
  private poetryList: Poetry[] = []
  private solarTermList: SolarTerm[] = []
  private customList: Custom[] = []
  private etiquetteList: Etiquette[] = []
  private heritageList: Heritage[] = []
  private colorList: TraditionalColor[] = []

  private loaded: boolean = false

  // 加载所有数据
  async loadAllData(): Promise<void> {
    if (this.loaded) return
    try {
      const [poetry, solarTerms, customs, etiquette, heritage, colors] = await Promise.all([
        ResourceUtil.readJson<Poetry[]>('data/poetry.json'),
        ResourceUtil.readJson<SolarTerm[]>('data/solar_terms.json'),
        ResourceUtil.readJson<Custom[]>('data/customs.json'),
        ResourceUtil.readJson<Etiquette[]>('data/etiquette.json'),
        ResourceUtil.readJson<Heritage[]>('data/heritage.json'),
        ResourceUtil.readJson<TraditionalColor[]>('data/traditional_colors.json'),
      ])
      this.poetryList = poetry
      this.solarTermList = solarTerms
      this.customList = customs
      this.etiquetteList = etiquette
      this.heritageList = heritage
      this.colorList = colors
      this.loaded = true
      console.info('All data loaded successfully')
    } catch (err) {
      console.error('Failed to load data: ' + JSON.stringify(err))
      // 尝试逐个加载，不因单个文件失败而阻断
      this.loadSafely()
    }
  }

  private async loadSafely(): Promise<void> {
    const loaders = [
      { key: 'poetry', path: 'data/poetry.json', setter: (d: Poetry[]) => { this.poetryList = d } },
      { key: 'solar', path: 'data/solar_terms.json', setter: (d: SolarTerm[]) => { this.solarTermList = d } },
      { key: 'custom', path: 'data/customs.json', setter: (d: Custom[]) => { this.customList = d } },
      { key: 'etiquette', path: 'data/etiquette.json', setter: (d: Etiquette[]) => { this.etiquetteList = d } },
      { key: 'heritage', path: 'data/heritage.json', setter: (d: Heritage[]) => { this.heritageList = d } },
      { key: 'color', path: 'data/traditional_colors.json', setter: (d: TraditionalColor[]) => { this.colorList = d } },
    ]
    for (const loader of loaders) {
      try {
        const data = await ResourceUtil.readJson<any[]>(loader.path)
        loader.setter(data)
      } catch (err) {
        console.warn(`Failed to load ${loader.key}: ${JSON.stringify(err)}`)
      }
    }
    this.loaded = true
  }

  // ============ 诗词 ============
  getPoetryList(): Poetry[] {
    return this.poetryList
  }

  getPoetryById(id: string): Poetry | undefined {
    return this.poetryList.find(p => p.id === id)
  }

  getPoetryByDynasty(dynasty: string): Poetry[] {
    return this.poetryList.filter(p => p.dynasty === dynasty)
  }

  getPoetryByTag(tag: string): Poetry[] {
    return this.poetryList.filter(p => p.tags.includes(tag))
  }

  getPoetryByIds(ids: string[]): Poetry[] {
    return this.poetryList.filter(p => ids.includes(p.id))
  }

  // ============ 节气 ============
  getSolarTermList(): SolarTerm[] {
    return this.solarTermList
  }

  getSolarTermById(id: string): SolarTerm | undefined {
    return this.solarTermList.find(s => s.id === id)
  }

  getCurrentSolarTerm(): SolarTerm | undefined {
    const now = new Date()
    const month = now.getMonth() + 1
    const day = now.getDate()
    // 简易匹配：按月份和日期范围
    for (const term of this.solarTermList) {
      const dateStr = term.date
      if (this.isDateInRange(month, day, dateStr)) {
        return term
      }
    }
    return this.solarTermList[0]
  }

  private isDateInRange(month: number, day: number, dateRange: string): boolean {
    // dateRange 格式如 "2月4日前后" 或 "每月..."
    const match = dateRange.match(/(\d+)月(\d+)日/)
    if (match) {
      const m = parseInt(match[1])
      const d = parseInt(match[2])
      return month === m && Math.abs(day - d) <= 7
    }
    return false
  }

  // ============ 习俗 ============
  getCustomList(): Custom[] {
    return this.customList
  }

  getCustomById(id: string): Custom | undefined {
    return this.customList.find(c => c.id === id)
  }

  getCustomsByCategory(category: string): Custom[] {
    return this.customList.filter(c => c.category === category)
  }

  // ============ 礼仪 ============
  getEtiquetteList(): Etiquette[] {
    return this.etiquetteList
  }

  getEtiquetteById(id: string): Etiquette | undefined {
    return this.etiquetteList.find(e => e.id === id)
  }

  getEtiquetteByCategory(category: string): Etiquette[] {
    return this.etiquetteList.filter(e => e.category === category)
  }

  // ============ 非遗 ============
  getHeritageList(): Heritage[] {
    return this.heritageList
  }

  getHeritageById(id: string): Heritage | undefined {
    return this.heritageList.find(h => h.id === id)
  }

  getHeritageByCategory(category: string): Heritage[] {
    return this.heritageList.filter(h => h.category === category)
  }

  // ============ 传统色 ============
  getColorList(): TraditionalColor[] {
    return this.colorList
  }

  getColorById(id: string): TraditionalColor | undefined {
    return this.colorList.find(c => c.id === id)
  }

  getColorsByCategory(category: string): TraditionalColor[] {
    return this.colorList.filter(c => c.category === category)
  }

  getColorsBySolarTerm(solarTermId: string): TraditionalColor[] {
    return this.colorList.filter(c => c.solarTermId === solarTermId)
  }

  // ============ 搜索 ============
  searchAll(keyword: string): CommonItem[] {
    if (!keyword.trim()) return []
    const kw = keyword.toLowerCase()
    const results: CommonItem[] = []

    // 搜索诗词
    this.poetryList.forEach(p => {
      if (p.title.toLowerCase().includes(kw) ||
        p.author.toLowerCase().includes(kw) ||
        p.content.some(c => c.toLowerCase().includes(kw)) ||
        p.tags.some(t => t.includes(kw))) {
        results.push({
          id: p.id,
          title: p.title,
          subtitle: `${p.dynasty} · ${p.author}`,
          category: CategoryType.POETRY,
          extra: p.content[0]
        })
      }
    })

    // 搜索节气
    this.solarTermList.forEach(s => {
      if (s.name.includes(kw) || s.description.toLowerCase().includes(kw) ||
        s.customs.some(c => c.includes(kw))) {
        results.push({
          id: s.id,
          title: s.name,
          subtitle: s.date,
          category: CategoryType.SOLAR_TERM,
          extra: s.threePeriods[0] || ''
        })
      }
    })

    // 搜索习俗
    this.customList.forEach(c => {
      if (c.name.includes(kw) || c.description.toLowerCase().includes(kw) ||
        c.category.includes(kw)) {
        results.push({
          id: c.id,
          title: c.name,
          subtitle: c.category,
          category: CategoryType.CUSTOM
        })
      }
    })

    // 搜索礼仪
    this.etiquetteList.forEach(e => {
      if (e.name.includes(kw) || e.description.toLowerCase().includes(kw) ||
        e.category.includes(kw)) {
        results.push({
          id: e.id,
          title: e.name,
          subtitle: e.category,
          category: CategoryType.ETIQUETTE
        })
      }
    })

    // 搜索非遗
    this.heritageList.forEach(h => {
      if (h.name.includes(kw) || h.description.toLowerCase().includes(kw) ||
        h.category.includes(kw) || (h.region && h.region.includes(kw))) {
        results.push({
          id: h.id,
          title: h.name,
          subtitle: `${h.category} · ${h.level}`,
          category: CategoryType.HERITAGE
        })
      }
    })

    // 搜索传统色
    this.colorList.forEach(c => {
      if (c.name.includes(kw) || (c.origin && c.origin.includes(kw)) ||
        (c.meaning && c.meaning.includes(kw)) || c.category.includes(kw)) {
        results.push({
          id: c.id,
          title: c.name,
          subtitle: `${c.hex} · ${c.category}`,
          category: CategoryType.COLOR,
          extra: c.hex
        })
      }
    })

    return results
  }

  // 按板块搜索
  searchByCategory(keyword: string, category: CategoryType): CommonItem[] {
    return this.searchAll(keyword).filter(r => r.category === category)
  }

  // 获取收藏的条目
  getFavoriteItems(ids: string[]): CommonItem[] {
    const items: CommonItem[] = []
    ids.forEach(id => {
      const poetry = this.poetryList.find(p => p.id === id)
      if (poetry) {
        items.push({ id: poetry.id, title: poetry.title, subtitle: `${poetry.dynasty} · ${poetry.author}`, category: CategoryType.POETRY })
        return
      }
      const term = this.solarTermList.find(s => s.id === id)
      if (term) {
        items.push({ id: term.id, title: term.name, subtitle: term.date, category: CategoryType.SOLAR_TERM })
        return
      }
      const custom = this.customList.find(c => c.id === id)
      if (custom) {
        items.push({ id: custom.id, title: custom.name, subtitle: custom.category, category: CategoryType.CUSTOM })
        return
      }
      const etiquette = this.etiquetteList.find(e => e.id === id)
      if (etiquette) {
        items.push({ id: etiquette.id, title: etiquette.name, subtitle: etiquette.category, category: CategoryType.ETIQUETTE })
        return
      }
      const heritage = this.heritageList.find(h => h.id === id)
      if (heritage) {
        items.push({ id: heritage.id, title: heritage.name, subtitle: heritage.category, category: CategoryType.HERITAGE })
        return
      }
      const color = this.colorList.find(c => c.id === id)
      if (color) {
        items.push({ id: color.id, title: color.name, subtitle: color.hex, category: CategoryType.COLOR })
        return
      }
    })
    return items
  }
}

// 单例
export const dataRepo = new DataRepository()
