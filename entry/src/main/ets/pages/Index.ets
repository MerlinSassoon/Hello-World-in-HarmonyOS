// pages/Index.ets
import { SceneData, SceneContent } from '../models/SceneData';
import { CombatLogic } from '../models/CombatLogic';
import { LoadingSpinner } from '../components/LoadingSpinner';
import { MainTextArea } from '../components/MainTextArea';
import { SubTextArea } from '../components/SubTextArea';
import { CombatArea } from '../components/CombatArea';

@Entry
@Component
struct Index {
  @State sceneData: SceneData | null = null;
  @State currentSceneName: string = '蒙德城';
  @State sceneContent: SceneContent | null = null;
  @State isCombatMode: boolean = false;
  @State combatLogic: CombatLogic = new CombatLogic();
  @State combatTarget: string = '';
  @State isLoading: boolean = false;

  @State showSideBar: boolean = false;  // 侧边栏浮层显隐控制（核心开关）
  @State private triggerBounce: number = 0  // 触发弹跳的计数器

  aboutToAppear(): void {
    this.init();
  }

  async init(): Promise<void> {
    this.isLoading = true;

    // ✅ 在这里获取 context 并初始化 sceneData
    const context = this.getUIContext().getHostContext();
    this.sceneData = SceneData.getInstance(context);

    await this.sceneData.loadIndexes();
    await this.loadScene(this.currentSceneName);
    this.isLoading = false;
  }

  async loadScene(sceneName: string): Promise<void> {
    if (!this.sceneData) return;  // 防御性检查

    this.isLoading = true;
    const main_content = await this.sceneData.loadMainText(sceneName);
    this.sceneContent = main_content;
    this.currentSceneName = sceneName;
    //副文本区模块，根据位置硬编码调整内容
    const sub_content = await this.sceneData.loadSubText('scene');
    this.sceneData.addActions(sceneName, sub_content[0]);

    this.isLoading = false;
  }

  async onSceneElementClick(id: string, actionType: string, classNames: string[]): Promise<void> {
    console.log(`点击: ${id}, 类型: ${actionType}, 类: ${classNames.join(',')}`);

    switch(actionType) {
      case 'combat':
        // 进入战斗
        this.combatTarget = id;
        if (this.sceneData){
          const sub_content = await this.sceneData.loadSubText('combat');
          this.sceneData.addActions(id, sub_content[0]);
          const sub_rule = await this.sceneData.loadSubText('rule');
          this.sceneData.getRules(sub_rule);
        }
        this.combatLogic.initCards();
        this.isCombatMode = true;
        break;

      case 'navigate':
        // 场景跳转
        this.loadScene(id);
        break;

      case 'dialogue':
        // 对话
        //this.addLog(`与 ${id} 对话`);
        break;

      case 'pick':
        // 采摘（带次数限制）
        //this.pickFlower(id);
        break;

      default:
        //this.addLog(`点击了: ${id}`);
    }

  }

  async onCombatEnd(winner: string, loser: string): Promise<void> {
    if (!this.sceneData) return;  // 防御性检查

    this.isCombatMode = false;
    if (this.sceneData){
      const sub_content = await this.sceneData.loadSubText('afterCombat');
      this.sceneData.addActions(loser, sub_content[0], winner);
    }
    // 返回战斗前场景
    this.loadScene(this.sceneData.sceneRoad[this.sceneData.currentPointer]);
  }

  build() {
    Stack({ alignContent: Alignment.Start }) {
      // 竖向排列：顶部图标栏；中部主文本区+副文本区/战斗区；
      Column() {
        // 图标栏
        Row() {
          // 侧边栏唤出按钮
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.externaldrive_fill_3'))
              .fontSize($r('app.float.icon_size'))
              .fontColor([$r('app.color.UI_icon_color')])
              .renderingStrategy(SymbolRenderingStrategy.SINGLE)  // 单色渲染模式
              .symbolEffect(new BounceSymbolEffect(), this.triggerBounce) // 弹跳动效，持续播放
          }
          .width($r('app.float.button_width'))
          .height($r('app.float.button_height'))
          .backgroundColor(Color.Transparent)
          .stateEffect(false)
          .onClick(() => {
            this.triggerBounce++; // 改变触发值，播放动画

            this.showSideBar = true // 打开侧边栏浮层
          })
        }
        .width('100%')
        .height($r('app.float.navigation_bar_height'))
        .justifyContent(FlexAlign.Start)

        // ---------- 第一层（底层）：主内容区 ----------
        // 永远全屏显示，不受侧边栏影响，布局保持原样
        if (this.isCombatMode) {
          // 战斗界面
          CombatArea({
            targetName: this.combatTarget,
            onLogAdd: (msg: string[]) => this.sceneData?.getRules(msg ?? []),
            onCombatEnd: (winner: string, loser: string) => this.onCombatEnd(winner, loser)
          })
            .layoutWeight(1)
        } else {
          // 文本探索界面
          MainTextArea({
            sceneContent: this.sceneContent,
            currentScene: this.currentSceneName,
            onNavigate: (target: string) => this.loadScene(target),
            onElementClick: (
              id: string, actionType: string, classNames: string[]
            ) => this.onSceneElementClick(id, actionType, classNames)
          })
            .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.normal_background'))

      if (this.showSideBar){
        Stack({alignContent: Alignment.Start}){
          // 第二层：半透明遮罩（点击关闭侧边栏）
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor($r('app.color.normal_background_opacity'))  // 半透明遮罩
            .onClick(() => {
              this.getUIContext().animateTo({ duration: 300 }, () => {
                this.showSideBar = false  // 点击遮罩关闭
              });
            })
            .transition(
              // 遮罩淡入淡出动画
              TransitionEffect.opacity(0)
                .animation({ duration: 300, curve: Curve.EaseOut })
                .combine(TransitionEffect.IDENTITY)
            )

          // 第三层：侧边栏本体（从左侧滑出）
          SubTextArea({
            isCombatMode: this.isCombatMode,
            showSideBar: $showSideBar,
            subActions: this.sceneData?.subActions ?? [],
            subRules: this.sceneData?.subRules ?? [],
          })
        }
        .width('100%')
        .height('100%')
      }


      if (this.isLoading) {
        LoadingSpinner()
      }
    }
    .width('100%')
    .height('100%')
  }
}