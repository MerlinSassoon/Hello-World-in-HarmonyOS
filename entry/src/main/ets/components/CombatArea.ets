// components/CombatArea.ets
import { CardData } from '../models/CombatLogic';
import { CombatState, CombatPhase } from '../models/CombatState';

@Component
export struct CombatArea {
  @Prop targetName: string = '对手'
  onLogAdd: (msg: string[]) => void = () => {};
  onCombatEnd: (winner: string, loser: string) => void = () => {};

  @State private combatState: CombatState = new CombatState();
  @State private phase: CombatPhase = CombatPhase.IDLE;
  @State private roundTip: string = '';
  @State private showTip: boolean = false;
  @State private playerScore: number = 0;
  @State private monsterScore: number = 0;
  @State private playerCards: CardData[] = [];
  @State private monsterCards: CardData[] = [];
  @State private playerHandShape: string = '';
  @State private monsterHandShape: string = '';
  @State private availableShapes: string[] = ['剪刀', '石头', '布'];
  @State private selectedHeartIndex: number = -1;
  @State private isProcessing: boolean = true;
  @State private isCardSelectable: boolean = false;

  aboutToAppear(): void {
    // 设置回调
    this.combatState.setCallbacks({
      onStateChange: (phase: CombatPhase) => {
        this.phase = phase;
        this.updateAvailableShapes();
        this.updateIsCardSelectable();
      },
      onTipChange: (tip: string, show: boolean) => {
        this.roundTip = tip;
        this.showTip = show;
      },
      onLogAdd: (msg: string) => {
        this.onLogAdd([msg]);
      },
      onCombatEnd: (winner: string, loser: string) => {
        this.onCombatEnd(winner, loser);
      },
      onScoreUpdate: (playerScore: number, monsterScore: number) => {
        this.playerScore = playerScore;
        this.monsterScore = monsterScore;
      },
      onCardUpdate: (playerCards: CardData[], monsterCards: CardData[]) => {
        this.playerCards = playerCards;
        this.monsterCards = monsterCards;
      },
      onIsProcessingUpdate: (isProcessing: boolean) => {
        this.isProcessing = isProcessing;
      }
    });

    // 启动战斗
    this.startCombat();
  }

  private startCombat(): void {
    this.combatState.startCombat();
  }

  private updateAvailableShapes(): void {
    if (this.phase === CombatPhase.FINAL_SHAPE) {
      this.availableShapes = this.combatState.getAvailableShapes();
    } else {
      this.availableShapes = ['剪刀', '石头', '布'];
    }
  }

  private isShapeEnabled(shape: string): boolean {
    if (this.isProcessing) return false;

    switch (this.phase) {
      case CombatPhase.HAND_SHAPE:
        return true;
      case CombatPhase.FINAL_SHAPE:
        return this.availableShapes.includes(shape);
      default:
        return false;
    }
  }

  private handleShapeClick(shape: string): void {
    if (this.isProcessing) return;

    this.isProcessing = true;

    if (this.phase === CombatPhase.HAND_SHAPE) {
      this.combatState.selectPlayerHandShape(shape).finally(() => {
        //this.isProcessing = false;
        this.updateAvailableShapes();
      });
    } else if (this.phase === CombatPhase.FINAL_SHAPE) {
      this.combatState.selectPlayerFinalShape(shape).finally(() => {
        //this.isProcessing = false;
      });
    } else {
      this.isProcessing = false;
    }
  }

  private handleHeartCardClick(index: number): void {
    if (this.phase !== CombatPhase.HEART_CARD || this.isProcessing) return;

    this.isProcessing = true;
    this.selectedHeartIndex = index;

    this.combatState.selectPlayerHeartCard(index).finally(() => {
      //this.isProcessing = false;
      this.selectedHeartIndex = -1;
    });
  }

  private getPhaseText(): string {
    switch (this.phase) {
      case CombatPhase.IDLE: return '准备中...';
      case CombatPhase.HAND_SHAPE: return '选择初始手型';
      case CombatPhase.HEART_CARD: return '选择心牌';
      case CombatPhase.FINAL_SHAPE: return '选择最终手型';
      case CombatPhase.SETTLEMENT: return '结算中...';
      case CombatPhase.END: return '战斗结束';
      default: return '';
    }
  }

  private getCardDisplay(card: CardData): string {
    // 心牌选择阶段显示"?"，其他阶段显示实际值
    if (this.phase === CombatPhase.HEART_CARD) {
      return '?';
    }
    return card.value;
  }

  private updateIsCardSelectable(): void {
    //console.log(`${this.phase} ${this.isCardSelectable} ${this.isProcessing}`)
    if (this.phase === CombatPhase.HEART_CARD &&
      !this.isProcessing){
      this.isCardSelectable = true;
    }else{
      this.isCardSelectable = false;
    }
  }

  // 重置战斗
  resetCombat(): void {
    if (this.isProcessing) return;
    this.combatState.reset();
    this.startCombat();
  }

  build() {
    Column() {
      // === 顶部：对手信息 ===
      Row() {
        Text(`${this.targetName}`)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
        Text(`分数: ${this.monsterScore}`)
          .fontSize(14)
          .fontColor('#888')
          .margin({ left: 10 })
        Text(`心牌: ${this.monsterCards.length}`)
          .fontSize(14)
          .fontColor('#888')
          .margin({ left: 10 })
      }
      .width('100%')
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .justifyContent(FlexAlign.Start)

      // === 牌桌 ===
      Stack() {
        // 背景
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#2D5A27')
          .border({ width: 3, color: '#D4AF37', radius: 15 })

        // 怪物手牌（背面）
        Row() {
          ForEach(this.monsterCards, (_card: CardData, _index: number) => {
            this.CardItem('?', true)
          }, (item: CardData) => item.id)
        }
        .width('80%')
        .justifyContent(FlexAlign.End)
        .border({
          width: 2,
          style: BorderStyle.Dashed,
          color: Color.White,
          radius: 10
        })
        .position({ x: '95%', y: '10%' })
        .translate({ x: '-100%' })

        // 回合提示
        if (this.showTip) {
          Column() {
            Text(this.roundTip)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD700')
              .textAlign(TextAlign.Center)
          }
          .padding(20)
          .transition(TransitionEffect.OPACITY.animation({ duration: 300 }))
          .position({ x: '50%', y: '50%' })
          .translate({ x: '-50%', y: '-50%' })
        }

        // 玩家手牌
        Row() {
          ForEach(this.playerCards, (card: CardData, index: number) => {
            this.CardItem(
              card.value,
              false,
              () => {
                if (this.isCardSelectable) {
                  this.handleHeartCardClick(index);
                }
              }
            )
          }, (item: CardData) => item.id)
        }
        .width('80%')
        .justifyContent(FlexAlign.Start)
        .border({
          width: 2,
          style: BorderStyle.Dashed,
          color: Color.White,
          radius: 10
        })
        .position({x:"5%", y: '90%' })
        .translate({ y: '-100%' })
      }
      .width('100%')
      .layoutWeight(8)
      .padding(10)

      // === 底部：玩家信息 ===
      Row() {
        Text('你')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
        Text(`分数: ${this.playerScore}`)
          .fontSize(14)
          .fontColor('#888')
          .margin({ left: 10 })
        Text(`手型: ${this.combatState.getPlayerHandShape() || '未选'}`)
          .fontSize(14)
          .fontColor('#888')
          .margin({ left: 10 })
      }
      .width('100%')
      .padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .justifyContent(FlexAlign.Start)

      // === 手型按钮 ===
      Column() {
        Text(this.getPhaseText())
          .fontSize(14)
          .fontColor('#666')
          .margin({ bottom: 5 })

        Row() {
          ForEach(this.availableShapes, (shape: string) => {
            Button(shape)
              .margin({ left: 8, right: 8 })
              .fontSize(16)
              .fontColor($r('app.color.button_text_color'))
              .backgroundColor($r('app.color.button_background'))
              .enabled(this.isShapeEnabled(shape))
              .opacity(this.isShapeEnabled(shape) ? 1 : 0.4)
              .onClick(() => {
                this.handleShapeClick(shape);
              })
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .padding({ top: 10, bottom: 15 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  // 卡片构建函数
  @Builder
  CardItem(text: string, isMonster: boolean, onClick?: () => void) {
    Column() {
      Text(text)
        .width(50)
        .height(75)
        .backgroundColor('#B87333')
        .border({
          width: this.isCardSelectable ? 2 : 1,
          color: this.isCardSelectable ? '#FFD700' : '#D4AF37',
          radius: 5
        })
        .fontSize(25)
        .fontColor('#F5E6D3')
        .textAlign(TextAlign.Center)
        .onClick(() => {
          if (onClick) onClick();
        })
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })
        .margin({ left: 3, right: 3, top: 5, bottom: 5 })
        .enabled(this.isCardSelectable && !isMonster)
    }
  }
}