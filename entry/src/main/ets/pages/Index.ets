// 华夏手册 - 首页（Navigation框架 + 底部Tab）

import { dataRepo } from '../viewmodel/DataRepository'
import { PreferencesUtil, PREF_KEYS } from '../common/utils/PreferencesUtil'
import { ResourceUtil } from '../common/utils/ResourceUtil'
import { DailyCard } from '../components/DailyCard'
import { SectionHeader } from '../components/SectionHeader'
import { SearchBar } from '../components/SearchBar'
import { CategoryType, CATEGORIES } from '../common/constants/Constants'
import { CardAnimConfig } from '../common/utils/CardAnimConfig'
import { SolarTerm } from '../model/SolarTerm'
import { TraditionalColor } from '../model/TraditionalColor'
import router from '@ohos.router'
import { ConfigurationConstant } from '@kit.AbilityKit'

interface DailyCardData {
  id: string
  title: string
  subtitle: string
  content: string
  type: string
  bgColor1: string
  bgColor2: string
}

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State currentCardIndex: number = 0
  @State dailyCards: DailyCardData[] = []
  @State currentSolarTerm: SolarTerm | null = null
  @State isDark: boolean = false
  @State dataLoaded: boolean = false
  @State gridCardScale: number = 1.0
  @State listCardScale: number = 1.0

  private tabsController: TabsController = new TabsController()

  aboutToAppear() {
    this.initData()
  }

  private async initData() {
    try {
      await PreferencesUtil.init(getContext(this))
      ResourceUtil.init(getContext(this).resourceManager)
      await dataRepo.loadAllData()

      // 读取暗色模式设置
      this.isDark = await PreferencesUtil.getBoolean(PREF_KEYS.DARK_MODE, false)
      AppStorage.setOrCreate('isDarkMode', this.isDark)

      // 读取字体大小设置
      const fontSizeScale = await PreferencesUtil.getNumber(PREF_KEYS.FONT_SIZE, 1.0)
      AppStorage.setOrCreate('fontSizeScale', fontSizeScale)

      // 加载收藏数据
      this.loadFavorites()

      // 获取当前节气
      this.currentSolarTerm = dataRepo.getCurrentSolarTerm() || null

      // 构建每日一卡数据
      this.buildDailyCards()

      this.dataLoaded = true
    } catch (err) {
      console.error('Init data failed: ' + JSON.stringify(err))
      this.dataLoaded = true
    }
  }

  private buildDailyCards() {
    const cards: DailyCardData[] = []

    // 节气卡
    const term = this.currentSolarTerm
    if (term) {
      cards.push({
        id: term.id,
        title: term.name,
        subtitle: term.date,
        content: term.threePeriods.join('；'),
        type: 'solar_term',
        bgColor1: '#2E5C8A',
        bgColor2: '#1A3A5C'
      })
    }

    // 诗词卡 - 随机选几首
    const poetryList = dataRepo.getPoetryList()
    const selectedPoetry = poetryList.slice(0, 3)
    const poetryColors = [
      ['#C04851', '#8A3050'],
      ['#6B4C9A', '#4A3470'],
      ['#2E8B57', '#1A5C3A']
    ]
    selectedPoetry.forEach((p, i) => {
      const colors = poetryColors[i % poetryColors.length]
      cards.push({
        id: p.id,
        title: p.title,
        subtitle: `${p.dynasty} · ${p.author}`,
        content: p.content.join(''),
        type: 'poetry',
        bgColor1: colors[0],
        bgColor2: colors[1]
      })
    })

    // 传统色卡
    const colorList = dataRepo.getColorList()
    if (colorList.length > 0) {
      const c = colorList[Math.floor(Math.random() * Math.min(10, colorList.length))]
      cards.push({
        id: c.id,
        title: c.name,
        subtitle: c.hex,
        content: c.origin || c.meaning || `${c.category}色系`,
        type: 'color',
        bgColor1: c.hex,
        bgColor2: this.darkenColor(c.hex, 0.6)
      })
    }

    this.dailyCards = cards
  }

  private darkenColor(hex: string, factor: number): string {
    try {
      const r = parseInt(hex.slice(1, 3), 16)
      const g = parseInt(hex.slice(3, 5), 16)
      const b = parseInt(hex.slice(5, 7), 16)
      return `#${Math.floor(r * factor).toString(16).padStart(2, '0')}${Math.floor(g * factor).toString(16).padStart(2, '0')}${Math.floor(b * factor).toString(16).padStart(2, '0')}`
    } catch {
      return '#333333'
    }
  }

  build() {
    Column() {
      // 主内容区 - Tabs
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        // Tab1: 首页/发现
        TabContent() {
          this.HomeContent()
        }
        .tabBar(this.TabBuilder(0, '发现', '🏠'))

        // Tab2: 文化百科
        TabContent() {
          this.EncyclopediaContent()
        }
        .tabBar(this.TabBuilder(1, '百科', '📖'))

        // Tab3: 搜索
        TabContent() {
          this.SearchContent()
        }
        .tabBar(this.TabBuilder(2, '搜索', '🔍'))

        // Tab4: 我的
        TabContent() {
          this.ProfileContent()
        }
        .tabBar(this.TabBuilder(3, '我的', '👤'))
      }
      .width('100%')
      .layoutWeight(1)
      .barBackgroundColor($r('app.color.background'))
      .barMode(BarMode.Fixed)
      .onChange((index: number) => {
        this.currentIndex = index
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  // ============ Tab图标构建 ============
  @Builder
  TabBuilder(index: number, name: string, icon: string) {
    Column() {
      Text(icon)
        .fontSize(22)
      Text(name)
        .fontSize(11)
        .margin({ top: 2 })
        .fontColor(this.currentIndex === index ? $r('app.color.tab_active') : $r('app.color.tab_inactive'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  // ============ 首页内容 ============
  @Builder
  HomeContent() {
    Scroll() {
      Column() {
        // 标题栏
        Row() {
          Text('华夏手册')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Blank()

          Text('🌙')
            .fontSize(22)
            .onClick(() => {
              // 跳转设置页
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 8 })

        // 搜索栏
        Row() {
          SearchBar({
            onClick: () => {
              this.currentIndex = 2
              this.tabsController.changeIndex(2)
            }
          })
        }
        .padding({ left: 16, right: 16 })

        // 每日一卡
        SectionHeader({ title: '每日一卡' })

        if (this.dailyCards.length > 0) {
          Swiper() {
            ForEach(this.dailyCards, (card: DailyCardData) => {
              DailyCard({
                title: card.title,
                subtitle: card.subtitle,
                content: card.content,
                type: card.type,
                bgColor1: card.bgColor1,
                bgColor2: card.bgColor2,
                onCardClick: () => {
                  this.onDailyCardClick(card)
                }
              })
            }, (card: DailyCardData) => card.id)
          }
          .width('100%')
          .height(220)
          .margin({ left: 16, right: 16 })
          .autoPlay(true)
          .interval(5000)
          .indicatorStyle({
            color: 'rgba(255,255,255,0.4)',
            selectedColor: '#FFFFFF',
            size: 6
          })
          .onChange((index: number) => {
            this.currentCardIndex = index
          })
        }

        // 今日节气
        if (this.currentSolarTerm) {
          SectionHeader({
            title: '今日节气',
            onMoreClick: () => {
              this.navigateToSolarTerm(this.currentSolarTerm!.id)
            }
          })

          Row() {
            Column() {
              Text(this.currentSolarTerm.name)
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.accent'))

              Text(this.currentSolarTerm.date)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })

              Text(this.currentSolarTerm.threePeriods[0] || '')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 8 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Column() {
              ForEach(this.currentSolarTerm.customs.slice(0, 3), (custom: string) => {
                Text('· ' + custom)
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 2 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }, (_: string, index: number) => `${index}`)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(16)
          .margin({ left: 16, right: 16 })
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetY: 2 })
          .onClick(() => {
            this.navigateToSolarTerm(this.currentSolarTerm!.id)
          })
        }

        // 探索板块
        SectionHeader({ title: '探索板块' })

        Grid() {
          ForEach(CATEGORIES, (cat: typeof CATEGORIES[0]) => {
            GridItem() {
              Column() {
                Text(cat.icon)
                  .fontSize(32)
                Text(cat.name)
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ top: 6 })
                Text(cat.desc)
                  .fontSize(11)
                  .fontColor($r('app.color.text_tertiary'))
                  .margin({ top: 2 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .padding(12)
              .borderRadius(12)
              .backgroundColor($r('app.color.surface'))
              .shadow({ radius: 2, color: 'rgba(0,0,0,0.04)', offsetY: 1 })
              .scale({ x: this.gridCardScale, y: this.gridCardScale })
              .onClick(() => {
                animateTo({ duration: 120, curve: Curve.Sharp }, () => {
                  this.gridCardScale = CardAnimConfig.SCALE_PRESSED
                })
                setTimeout(() => {
                  animateTo({ duration: 200, curve: Curve.Friction }, () => {
                    this.gridCardScale = CardAnimConfig.SCALE_NORMAL
                  })
                }, 120)
                this.navigateToCategory(cat.type)
              })
            }
            .padding(6)
          }, (cat: typeof CATEGORIES[0]) => cat.type)
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(0)
        .columnsGap(0)
        .width('100%')
        .padding({ left: 10, right: 10 })
        .height(360)

        Blank().height(20)
      }
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
  }

  // ============ 文化百科内容 ============
  @Builder
  EncyclopediaContent() {
    Column() {
      // 标题
      Text('文化百科')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .padding({ left: 16, top: 12, bottom: 8 })

      // 板块入口
      List() {
        ForEach(CATEGORIES, (cat: typeof CATEGORIES[0]) => {
          ListItem() {
            Row() {
              Text(cat.icon)
                .fontSize(36)
                .margin({ right: 16 })

              Column() {
                Text(cat.name)
                  .fontSize(17)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))

                Text(cat.desc)
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text('>')
                .fontSize(16)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 6, bottom: 6 })
            .shadow({ radius: 2, color: 'rgba(0,0,0,0.04)', offsetY: 1 })
            .scale({ x: this.listCardScale, y: this.listCardScale })
            .onClick(() => {
              animateTo({ duration: 120, curve: Curve.Sharp }, () => {
                this.listCardScale = CardAnimConfig.SCALE_PRESSED
              })
              setTimeout(() => {
                animateTo({ duration: 200, curve: Curve.Friction }, () => {
                  this.listCardScale = CardAnimConfig.SCALE_NORMAL
                })
              }, 120)
              this.navigateToCategory(cat.type)
            })
          }
        }, (cat: typeof CATEGORIES[0]) => cat.type)
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ top: 4 })
    }
    .width('100%')
    .height('100%')
  }

  // ============ 搜索内容 ============
  @Builder
  SearchContent() {
    this.SearchPage()
  }

  @State searchKeyword: string = ''
  @State searchResults: Array<{
    id: string; title: string; subtitle: string; category: CategoryType; extra?: string
  }> = []
  @State searchTab: number = 0

  @Builder
  SearchPage() {
    Column() {
      // 搜索输入
      Row() {
        TextInput({ placeholder: '搜索诗词、节气、习俗…', text: this.searchKeyword })
          .layoutWeight(1)
          .height(40)
          .fontSize(15)
          .borderRadius(20)
          .backgroundColor($r('app.color.search_bg'))
          .placeholderColor($r('app.color.text_tertiary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.searchKeyword = value
            this.doSearch()
          })
          .onSubmit(() => {
            this.doSearch()
          })
      }
      .padding({ left: 16, right: 16, top: 12 })

      // 热门搜索标签
      if (this.searchKeyword.length === 0) {
        Column() {
          Text('热门搜索')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(['春', '李白', '清明', '端午', '立春', '朱砂', '昆曲', '茶道', '中秋', '冬至'], (tag: string) => {
              Text(tag)
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(16)
                .backgroundColor($r('app.color.search_bg'))
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.searchKeyword = tag
                  this.doSearch()
                })
            }, (tag: string) => tag)
          }
          .padding({ left: 16, right: 16 })
        }
      }

      // 搜索结果
      if (this.searchResults.length > 0) {
        // 分类Tab
        Tabs() {
          TabContent() {
            this.SearchResultList(this.searchResults)
          }
          .tabBar('全部')

          TabContent() {
            this.SearchResultList(this.searchResults.filter(r => r.category === CategoryType.POETRY))
          }
          .tabBar('诗词')

          TabContent() {
            this.SearchResultList(this.searchResults.filter(r => r.category === CategoryType.SOLAR_TERM))
          }
          .tabBar('节气')

          TabContent() {
            this.SearchResultList(this.searchResults.filter(r =>
              r.category === CategoryType.CUSTOM || r.category === CategoryType.ETIQUETTE))
          }
          .tabBar('习俗礼仪')

          TabContent() {
            this.SearchResultList(this.searchResults.filter(r => r.category === CategoryType.HERITAGE))
          }
          .tabBar('非遗')

          TabContent() {
            this.SearchResultList(this.searchResults.filter(r => r.category === CategoryType.COLOR))
          }
          .tabBar('传统色')
        }
        .layoutWeight(1)
        .barMode(BarMode.Scrollable)
      } else if (this.searchKeyword.length > 0) {
        Column() {
          Text('未找到相关内容')
            .fontSize(15)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 60 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  SearchResultList(results: Array<{
    id: string; title: string; subtitle: string; category: CategoryType; extra?: string
  }>) {
    List() {
      ForEach(results, (item: typeof results[0]) => {
        ListItem() {
          Row() {
            Column() {
              Text(item.title)
                .fontSize(16)
                .fontColor($r('app.color.text_primary'))
                .fontWeight(FontWeight.Medium)

              Text(item.subtitle)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text(this.getCategoryName(item.category))
              .fontSize(12)
              .fontColor($r('app.color.accent'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
              .backgroundColor($r('app.color.tag_bg'))
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .margin({ left: 16, right: 16, top: 4, bottom: 4 })
          .onClick(() => {
            this.navigateByCategory(item.category, item.id)
          })
        }
      }, (item: typeof results[0]) => item.id)
    }
    .width('100%')
    .height('100%')
  }

  // ============ 我的内容 ============
  @State favorites: Array<{ id: string; title: string; subtitle: string; category: CategoryType }> = []

  private async loadFavorites() {
    const ids = await PreferencesUtil.getFavorites()
    this.favorites = dataRepo.getFavoriteItems(ids)
  }

  @Builder
  ProfileContent() {
    Column() {
      // 头部
      Row() {
        Column() {
          Text('华夏手册')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text('口袋里的华夏文化百科')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(16)

      // 功能列表
      List() {
        ListItem() {
          this.ProfileMenuItem('📚', '收藏夹', `${this.favorites.length}项`)
        }
        .onClick(() => {
          if (this.favorites.length > 0) {
            router.pushUrl({ url: 'pages/Favorites' })
          }
        })

        ListItem() {
          this.ProfileMenuItem('🕐', '浏览历史', '')
        }
        .onClick(() => {
          router.pushUrl({ url: 'pages/BrowseHistory' })
        })

        ListItem() {
          this.ProfileMenuItem('🌙', '暗黑模式', '', true)
        }

        ListItem() {
          this.ProfileMenuItem('\u2699\uFE0F', '设置', '')
            .onClick(() => {
              router.pushUrl({ url: 'pages/Settings' })
            })
        }

        ListItem() {
          this.ProfileMenuItem('\u2139\uFE0F', '关于华夏手册', 'V1.0')
        }
        .onClick(() => {
          router.pushUrl({ url: 'pages/About' })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ProfileMenuItem(icon: string, title: string, extra: string, isToggle: boolean = false) {
    Row() {
      Text(icon)
        .fontSize(22)
        .margin({ right: 12 })

      Text(title)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)

      if (isToggle) {
        Toggle({ type: ToggleType.Switch, isOn: this.isDark })
          .onChange((isOn: boolean) => {
            this.isDark = isOn
            AppStorage.setOrCreate('isDarkMode', isOn)
            PreferencesUtil.putBoolean(PREF_KEYS.DARK_MODE, isOn)
            const context = getContext(this)
            const colorMode = isOn ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK :
              ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
            context.getApplicationContext().setColorMode(colorMode)
          })
      } else {
        Text(extra)
          .fontSize(14)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ right: 4 })

        Text('>')
          .fontSize(14)
          .fontColor($r('app.color.text_tertiary'))
      }
    }
    .width('100%')
    .padding(16)
    .borderRadius(12)
    .backgroundColor($r('app.color.surface'))
    .margin({ top: 4, bottom: 4 })
  }

  // ============ 辅助方法 ============
  private doSearch() {
    if (!this.searchKeyword.trim()) {
      this.searchResults = []
      return
    }
    this.searchResults = dataRepo.searchAll(this.searchKeyword)
  }

  private getCategoryName(category: CategoryType): string {
    const names: Record<string, string> = {
      [CategoryType.POETRY]: '诗词',
      [CategoryType.SOLAR_TERM]: '节气',
      [CategoryType.CUSTOM]: '习俗',
      [CategoryType.ETIQUETTE]: '礼仪',
      [CategoryType.HERITAGE]: '非遗',
      [CategoryType.COLOR]: '传统色'
    }
    return names[category] || ''
  }

  private onDailyCardClick(card: DailyCardData) {
    this.navigateByCategory(card.type as CategoryType, card.id)
  }

  private navigateToCategory(type: CategoryType) {
    const catNames: Record<string, string> = {
      [CategoryType.POETRY]: '诗词',
      [CategoryType.SOLAR_TERM]: '节气',
      [CategoryType.CUSTOM]: '习俗',
      [CategoryType.ETIQUETTE]: '礼仪',
      [CategoryType.HERITAGE]: '非遗',
      [CategoryType.COLOR]: '传统色'
    }
    if (type === CategoryType.COLOR) {
      router.pushUrl({ url: 'pages/ColorPalette' })
    } else {
      router.pushUrl({ url: 'pages/CategoryList', params: { categoryType: type, title: catNames[type] } })
    }
  }

  private navigateToSolarTerm(id: string) {
    router.pushUrl({ url: 'pages/SolarTermDetail', params: { id: id } })
  }

  private navigateByCategory(category: CategoryType, id: string) {
    if (category === CategoryType.POETRY) {
      router.pushUrl({ url: 'pages/PoetryDetail', params: { id: id } })
    } else if (category === CategoryType.SOLAR_TERM) {
      router.pushUrl({ url: 'pages/SolarTermDetail', params: { id: id } })
    } else if (category === CategoryType.COLOR) {
      router.pushUrl({ url: 'pages/ColorPalette', params: { id: id } })
    } else {
      router.pushUrl({ url: 'pages/Detail', params: { id: id, categoryType: category } })
    }
  }
}
