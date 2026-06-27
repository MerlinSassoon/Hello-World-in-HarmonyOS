@Entry
@Component
struct GameJournalApp {
  // ============ 核心状态层 ============
  // 主内容区显示的文本（核心数据源，状态驱动UI更新）
  @State mainText: string = '欢迎来到冒险世界，前方是一片神秘的森林...'

  // 日志数组（侧边栏的数据源，所有系统都往这追加）
  @State journalLogs: LogEntry[] = []

  // 是否处于战斗状态（控制侧边栏是否显示战斗规则面板）
  @State isInBattle: boolean = false

  // 当前战斗规则描述（战斗系统会修改这个值）
  @State battleRules: string = ''

  // 侧边栏浮层显隐控制（核心开关）
  @State showSideBar: boolean = false

  // ============ 工具方法：日志追加 ============
  // 这是核心方法，所有系统都通过它来记录日志
  // type区分：'narrative'叙事、'battle'战斗、'system'系统、'discovery'发现
  private addLog(type: LogType, content: string) {
    this.journalLogs.push({
      id: Date.now().toString(),
      type: type,
      content: content,
      timestamp: new Date().toLocaleTimeString()
    })
  }

  build() {
    // ==================== Stack 三层叠加结构 ====================
    Stack({ alignContent: Alignment.Start }) {

      // ---------- 第一层（底层）：主内容区 ----------
      // 永远全屏显示，不受侧边栏影响，布局保持原样
      Column() {
        // 顶部导航栏
        Row() {
          // 侧边栏唤出按钮
          Button({ type: ButtonType.Circle }) {
            Image($r('app.media.head'))
              .width(20)
              .height(20)
          }
          .width(36)
          .height(36)
          .backgroundColor('#00000008')
          .onClick(() => {
            this.showSideBar = true
          })

          Text('冒险故事')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .margin({ left: 12 })

          Blank()

          // 战斗状态指示器（扩展点：可加buff/debuff图标）
          if (this.isInBattle) {
            Text('⚔️ 战斗中')
              .fontSize(14)
              .fontColor('#E74C3C')
              .fontWeight(FontWeight.Medium)
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 8 })

        // 主文本内容区（可交互文本，完全不受浮层影响）
        Scroll() {
          Column() {
            // 可点击文本构造器
            this.MainTextBuilder()

            // 战斗行动面板（条件显示）
            if (this.isInBattle) {
              this.BattleActionPanel()
            }

            // 扩展点：可在此添加对话选项、物品拾取提示等
          }
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.Blue)

      // ---------- 第二层+第三层（顶层）：浮层区域 ----------
      // 条件渲染，showSideBar为true时才出现
      if (this.showSideBar){
        Stack({alignContent: Alignment.Start}){
          // 第二层：半透明遮罩（点击关闭侧边栏）
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')  // 半透明黑色遮罩
            .constraintSize({ minHeight: '100%' })
            .opacity(this.showSideBar ? 1 : 0)  // 通过透明度控制
            .onClick(() => {
              this.showSideBar = false
            })

          /*// 第三层：侧边栏本体（从左侧滑出）
          Column() {
            // 标题栏（固定顶部）
            Row() {
              Text('📋 冒险日志')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)

              Blank()

              // 关闭按钮
              Button({ type: ButtonType.Circle }) {
                Image($r('sys.media.ohos_ic_public_close'))
                  .width(16)
                  .height(16)
              }
              .width(28)
              .height(28)
              .backgroundColor('#00000010')
              .onClick(() => {
                this.showSideBar = false
              })
            }
            .width('100%')
            .padding(16)
            .border({ width: { bottom: 1 }, color: '#E5E5E5' })

            // 战斗规则面板（条件显示，仅在战斗中可见）
            if (this.isInBattle) {
              Column() {
                Row() {
                  Text('⚔️')
                    .fontSize(20)
                  Text('战斗规则')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .margin({ left: 8 })
                }
                .margin({ bottom: 12 })

                Text(this.battleRules)
                  .fontSize(14)
                  .fontColor('#E74C3C')
                  .lineHeight(20)
                  .maxLines(3)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                // 扩展点：查看完整规则按钮
                // Button('查看详细规则').onClick(() => { 弹出规则弹窗 })
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFF3CD')
              .borderRadius(8)
              .margin(12)
            }

            // 日志列表（主体区域，自动滚动）
            List({ space: 8 }) {
              ForEach(this.journalLogs, (log: LogEntry, index: number) => {
                ListItem() {
                  this.LogItemBuilder(log)
                }
              }, (log: LogEntry) => log.id)
            }
            .width('100%')
            .height(200)
            .layoutWeight(1)  // 占据剩余空间
            .padding({ left: 16, right: 16 })
            .scrollBar(BarState.Off)

            // 底部操作栏（扩展点：清空、导出、筛选等）
            Row() {
              Button('清空日志')
                .fontSize(12)
                .height(32)
                .backgroundColor('#00000008')
                .onClick(() => {
                  this.journalLogs = []  // 清空日志
                })

              Blank()

              Button('导出')
                .fontSize(12)
                .height(32)
                .backgroundColor('#00000008')
                .onClick(() => {
                  console.log('导出日志功能')
                })
            }
            .width('100%')
            .padding(16)
            .border({ width: { top: 1 }, color: '#E5E5E5' })
          }
          .width(300)  // 侧边栏固定宽度
          .height('100%')  // 高度撑满
          .backgroundColor('#FAFAFA')
          .shadow({ radius: 20, color: '#00000030', offsetX: 4 })  // 右侧阴影体现层次
          .translate({ x: this.showSideBar ? 0 : -300 })
          .constraintSize({ minHeight: '100%' })*/
        }
        .width('100%')
        .height('100%')
        .clip(false)
        .hitTestBehavior(this.showSideBar ? HitTestMode.Default : HitTestMode.None)  // 隐藏时不响应点击
      }

    }
    .width('100%')
    .height('100%')
  }

  // ============ 日志项构造器（可自定义日志样式） ============
  @Builder
  LogItemBuilder(log: LogEntry) {
    Row() {
      // 左侧类型图标
      Text(this.getLogIcon(log.type))
        .fontSize(16)
        .margin({ right: 8 })

      // 日志内容
      Column() {
        Text(log.content)
          .fontSize(13)
          .fontColor(this.getLogColor(log.type))
          .lineHeight(18)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // 时间戳
        Text(log.timestamp)
          .fontSize(11)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .shadow({ radius: 2, color: '#00000008', offsetY: 1 })
    .onClick(() => {
      // 扩展点：点击日志项可跳转到对应文本位置
      console.log('点击日志项:', log.id)
    })
  }

  // ============ 主文本构造器（实现可点击文本） ============
  @Builder
  MainTextBuilder() {
    if (this.mainText.includes('[[')) {
      // 富文本模式：解析[[关键词]]为可点击片段
      Text() {
        Span('你站在森林边缘，')
          .fontSize(16)
          .lineHeight(24)

        Span('古老的橡树')
          .fontSize(16)
          .lineHeight(24)
          .fontColor('#3498DB')
          .decoration({ type: TextDecorationType.Underline })
          .onClick(() => {
            this.mainText = '古老的橡树上刻着神秘的符文，似乎隐藏着什么秘密...'
            this.addLog('discovery', '玩家发现了橡树上的符文')
          })

        Span('在月光下投下巨大的阴影。')
          .fontSize(16)
          .lineHeight(24)
      }
      .width('100%')
    } else {
      // 普通文本模式
      Text(this.mainText)
        .fontSize(16)
        .lineHeight(24)
        .width('100%')
    }
  }

  // ============ 战斗行动面板（扩展点） ============
  @Builder
  BattleActionPanel() {
    Column() {
      Text('选择你的行动：')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 12 })

      Row({ space: 12 }) {
        Button('攻击')
          .onClick(() => {
            this.mainText = '你挥剑冲向敌人，造成了15点伤害！'
            this.addLog('battle', '玩家发动攻击，造成15点伤害')
          })

        Button('防御')
          .onClick(() => {
            this.mainText = '你举起盾牌，准备格挡敌人的攻击。'
            this.addLog('battle', '玩家选择防御姿态')
          })

        Button('使用物品')
          .onClick(() => {
            this.mainText = '你使用了治疗药水，恢复了20点生命值。'
            this.addLog('battle', '玩家使用治疗药水，恢复20HP')
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
    .margin({ top: 20 })
  }

  // ============ 工具方法：日志图标和颜色 ============
  private getLogIcon(type: LogType): string {
    switch(type) {
      case 'narrative': return '📖'
      case 'battle': return '⚔️'
      case 'system': return '🔔'
      case 'discovery': return '💡'
    }
  }

  private getLogColor(type: LogType): string {
    switch(type) {
      case 'narrative': return '#2C3E50'
      case 'battle': return '#E74C3C'
      case 'system': return '#7F8C8D'
      case 'discovery': return '#F39C12'
    }
  }
}

// ============ 数据类型定义 ============
type LogType = 'narrative' | 'battle' | 'system' | 'discovery'

interface LogEntry {
  id: string
  type: LogType
  content: string
  timestamp: string
}