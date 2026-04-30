// 华夏手册 - rawfile资源读取工具

import { resourceManager } from '@kit.LocalizationKit'

export class ResourceUtil {
  private static resMgr: resourceManager.ResourceManager | null = null

  static init(resMgr: resourceManager.ResourceManager): void {
    ResourceUtil.resMgr = resMgr
  }

  // 读取rawfile中的JSON文件
  static async readJson<T>(filePath: string): Promise<T> {
    if (!ResourceUtil.resMgr) {
      throw new Error('ResourceManager not initialized')
    }
    try {
      const content = await ResourceUtil.resMgr.getRawFileContent(filePath)
      const text = String.fromCharCode(...new Uint8Array(content.buffer))
      return JSON.parse(text) as T
    } catch (err) {
      console.error(`Failed to read rawfile: ${filePath}, error: ${JSON.stringify(err)}`)
      throw err
    }
  }

  // 同步读取rawfile中的JSON文件（用于初始化）
  static readJsonSync<T>(filePath: string): T {
    if (!ResourceUtil.resMgr) {
      throw new Error('ResourceManager not initialized')
    }
    try {
      const content = ResourceUtil.resMgr.getRawFileContentSync(filePath)
      const text = String.fromCharCode(...new Uint8Array(content.buffer))
      return JSON.parse(text) as T
    } catch (err) {
      console.error('Failed to read rawfile sync: ' + filePath + ', error: ' + JSON.stringify(err))
      throw err
    }
  }
}
