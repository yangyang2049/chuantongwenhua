// 华夏手册 - Preferences本地存储工具

import { preferences } from '@kit.ArkData'
import { Context } from '@kit.AbilityKit'

const PREFERENCES_NAME = 'huaxia_prefs'

// 存储键名
export const PREF_KEYS = {
  FAVORITES: 'favorites',
  BROWSE_HISTORY: 'browse_history',
  DARK_MODE: 'dark_mode',
  FONT_SIZE: 'font_size',
  LAST_DAILY_CARD_DATE: 'last_daily_card_date',
  LAST_DAILY_CARD_INDEX: 'last_daily_card_index',
  SEARCH_HISTORY: 'search_history',
}

let prefsInstance: preferences.Preferences | null = null

export class PreferencesUtil {
  // 初始化
  static async init(context: Context): Promise<void> {
    try {
      prefsInstance = await preferences.getPreferences(context, PREFERENCES_NAME)
    } catch (err) {
      console.error('Preferences init failed: ' + JSON.stringify(err))
    }
  }

  // 获取字符串
  static async getString(key: string, defaultValue: string = ''): Promise<string> {
    if (!prefsInstance) return defaultValue
    try {
      return await prefsInstance.get(key, defaultValue) as string
    } catch {
      return defaultValue
    }
  }

  // 设置字符串
  static async putString(key: string, value: string): Promise<void> {
    if (!prefsInstance) return
    try {
      await prefsInstance.put(key, value)
      await prefsInstance.flush()
    } catch (err) {
      console.error('Preferences putString failed: ' + JSON.stringify(err))
    }
  }

  // 获取布尔值
  static async getBoolean(key: string, defaultValue: boolean = false): Promise<boolean> {
    if (!prefsInstance) return defaultValue
    try {
      return await prefsInstance.get(key, defaultValue) as boolean
    } catch {
      return defaultValue
    }
  }

  // 设置布尔值
  static async putBoolean(key: string, value: boolean): Promise<void> {
    if (!prefsInstance) return
    try {
      await prefsInstance.put(key, value)
      await prefsInstance.flush()
    } catch (err) {
      console.error('Preferences putBoolean failed: ' + JSON.stringify(err))
    }
  }

  // 获取数字
  static async getNumber(key: string, defaultValue: number = 0): Promise<number> {
    if (!prefsInstance) return defaultValue
    try {
      return await prefsInstance.get(key, defaultValue) as number
    } catch {
      return defaultValue
    }
  }

  // 设置数字
  static async putNumber(key: string, value: number): Promise<void> {
    if (!prefsInstance) return
    try {
      await prefsInstance.put(key, value)
      await prefsInstance.flush()
    } catch (err) {
      console.error('Preferences putNumber failed: ' + JSON.stringify(err))
    }
  }

  // 收藏相关操作
  static async getFavorites(): Promise<string[]> {
    const str = await PreferencesUtil.getString(PREF_KEYS.FAVORITES, '[]')
    try {
      return JSON.parse(str) as string[]
    } catch {
      return []
    }
  }

  static async toggleFavorite(id: string): Promise<boolean> {
    const favorites = await PreferencesUtil.getFavorites()
    const index = favorites.indexOf(id)
    if (index >= 0) {
      favorites.splice(index, 1)
      await PreferencesUtil.putString(PREF_KEYS.FAVORITES, JSON.stringify(favorites))
      return false
    } else {
      favorites.push(id)
      await PreferencesUtil.putString(PREF_KEYS.FAVORITES, JSON.stringify(favorites))
      return true
    }
  }

  static async isFavorite(id: string): Promise<boolean> {
    const favorites = await PreferencesUtil.getFavorites()
    return favorites.includes(id)
  }

  // 浏览历史
  static async getBrowseHistory(): Promise<string[]> {
    const str = await PreferencesUtil.getString(PREF_KEYS.BROWSE_HISTORY, '[]')
    try {
      return JSON.parse(str) as string[]
    } catch {
      return []
    }
  }

  static async addBrowseHistory(id: string): Promise<void> {
    let history = await PreferencesUtil.getBrowseHistory()
    history = history.filter(h => h !== id)
    history.unshift(id)
    if (history.length > 100) {
      history = history.slice(0, 100)
    }
    await PreferencesUtil.putString(PREF_KEYS.BROWSE_HISTORY, JSON.stringify(history))
  }

  // 搜索历史
  static async getSearchHistory(): Promise<string[]> {
    const str = await PreferencesUtil.getString(PREF_KEYS.SEARCH_HISTORY, '[]')
    try {
      return JSON.parse(str) as string[]
    } catch {
      return []
    }
  }

  static async addSearchHistory(keyword: string): Promise<void> {
    if (!keyword.trim()) return
    let history = await PreferencesUtil.getSearchHistory()
    history = history.filter(h => h !== keyword)
    history.unshift(keyword)
    if (history.length > 20) {
      history = history.slice(0, 20)
    }
    await PreferencesUtil.putString(PREF_KEYS.SEARCH_HISTORY, JSON.stringify(history))
  }

  static async clearSearchHistory(): Promise<void> {
    await PreferencesUtil.putString(PREF_KEYS.SEARCH_HISTORY, '[]')
  }
}
