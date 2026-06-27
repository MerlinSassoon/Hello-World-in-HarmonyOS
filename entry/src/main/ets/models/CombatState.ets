// models/CombatState.ets
import { CombatLogic, CardData } from './CombatLogic';

export enum CombatPhase {
  IDLE = 'idle',
  HAND_SHAPE = 'handShape',       // 选择初始手型
  HEART_CARD = 'heartCard',       // 选择心牌
  FINAL_SHAPE = 'finalShape',     // 选择最终手型
  SETTLEMENT = 'settlement',      // 结算中
  END = 'end'                     // 战斗结束
}

export interface CombatUIConfig {
  roundTipDuration: number;       // 提示显示时长(ms)
  animationDuration: number;      // 动画时长(ms)
  maxScore: number;              // 获胜所需分数
}

interface GeneratedTypeLiteralInterface {
  onStateChange?: (phase: CombatPhase) => void;
  onTipChange?: (tip: string, show: boolean) => void;
  onLogAdd?: (msg: string) => void;
  onCombatEnd?: (winner: string, loser: string) => void;
  onScoreUpdate?: (playerScore: number, monsterScore: number) => void;
  onCardUpdate?: (playerCards: CardData[], monsterCards: CardData[]) => void;
  onIsProcessingUpdate?: (isProcessing: boolean) => void;
}

export interface RoundTipController {
  finish: () => Promise<void>;
  cancel: () => void;
  updateText: (newText: string) => void;
}

// RoundTip
class RoundTip {
  private onTipChange: () => (text: string, show: boolean) => void;
  private currentText: string = '';

  constructor(onTipChange: () => (text: string, show: boolean) => void) {
    this.onTipChange = onTipChange;
  }

  destroy(): void {
    this.onTipChange()('', false);
  }

  async timeShow(roundText: string): Promise<void> {
    return new Promise<void>((resolve: () => void) => {
      this.currentText = roundText;
      this.onTipChange()(roundText, true);

      setTimeout(() => {
        this.onTipChange()('', false);
        setTimeout(() => {
          resolve();
        }, 300);
      }, 2400);
    });
  }

  async controllerShow(roundText: string): Promise<RoundTipController> {
    return new Promise<RoundTipController>((resolve: (controller: RoundTipController) => void) => {
      this.currentText = roundText;
      this.onTipChange()(roundText, true);

      const controller:  RoundTipController = {
        finish: (): Promise<void> => {
          console.log('🟢 controller.finish() 被调用');
          return new Promise<void>((finishResolve: () => void) => {
            console.log('⏳ 开始执行清理动画...');
            this.onTipChange()('', false);
            setTimeout(() => {
              console.log('✅ 清理完成');
              finishResolve();
            }, 300);
          });
        },
        cancel: (): void => {
          this.onTipChange()('', false);
          setTimeout(() => {
            // 清理完成
          }, 300);
        },
        updateText: (newText: string): void => {
          this.currentText = newText;
          this.onTipChange()(newText, true);
        }
      };

      resolve(controller);
    });
  }
}

export class CombatState {
  private logic: CombatLogic;
  private phase: CombatPhase = CombatPhase.IDLE;
  private round: number = 1;
  private isProcessing: boolean = false;
  private config: CombatUIConfig;

  // 回调函数
  private onStateChange: (phase: CombatPhase) => void = () => {};
  private onTipChange: (tip: string, show: boolean) => void = () => {};
  private onLogAdd: (msg: string) => void = () => {};
  private onCombatEnd: (winner: string, loser: string) => void = () => {};
  private onScoreUpdate: (playerScore: number, monsterScore: number) => void = () => {};
  private onCardUpdate: (playerCards: CardData[], monsterCards: CardData[]) => void = () => {};
  private onIsProcessingUpdate: (isProcessing: boolean) => void = () => {};

  //回合指示器
  private roundTip: RoundTip;

  constructor(config?: Partial<CombatUIConfig>) {
    this.logic = new CombatLogic();
    this.config = {
      roundTipDuration: config?.roundTipDuration ?? 2400,
      animationDuration: config?.animationDuration ?? 300,
      maxScore: config?.maxScore ?? 2,
    };
    this.logic.initCards();

    this.roundTip = new RoundTip(() => this.onTipChange);
  }

  // === 设置回调 ===
  setCallbacks(callbacks: GeneratedTypeLiteralInterface): void {
    if (callbacks.onStateChange) this.onStateChange = callbacks.onStateChange;
    if (callbacks.onTipChange) this.onTipChange = callbacks.onTipChange;
    if (callbacks.onLogAdd) this.onLogAdd = callbacks.onLogAdd;
    if (callbacks.onCombatEnd) this.onCombatEnd = callbacks.onCombatEnd;
    if (callbacks.onScoreUpdate) this.onScoreUpdate = callbacks.onScoreUpdate;
    if (callbacks.onCardUpdate) this.onCardUpdate = callbacks.onCardUpdate;
    if (callbacks.onIsProcessingUpdate) this.onIsProcessingUpdate = callbacks.onIsProcessingUpdate;
  }

  // === 公共Getter ===
  getPhase(): CombatPhase { return this.phase; }
  getRound(): number { return this.round; }
  getIsProcessing(): boolean { return this.isProcessing; }
  getLogic(): CombatLogic { return this.logic; }
  getConfig(): CombatUIConfig { return this.config; }

  // === 获取UI数据 ===
  getPlayerCards(): CardData[] { return this.logic.getPlayerCards(); }
  getMonsterCards(): CardData[] { return this.logic.getMonsterCards(); }
  getPlayerScore(): number { return this.logic.getPlayerScore(); }
  getMonsterScore(): number { return this.logic.getMonsterScore(); }
  getAvailableShapes(): string[] {
    return this.logic.getAvailableHandShapes('player');
  }
  getMonsterAvailableShapes(): string[] {
    return this.logic.getAvailableHandShapes('monster');
  }
  getPlayerHandShape(): string { return this.logic.getPlayerHandShape(); }
  getMonsterHandShape(): string { return this.logic.getMonsterHandShape(); }

  // === 核心战斗流程 ===

  // 开始战斗
  async startCombat(): Promise<void> {
    if (this.isProcessing) return;
    this.isProcessing = true;

    try {
      this.logic.resetCombat();
      this.round = 1;
      await this.startRound();
    } finally {
      this.isProcessing = false;
    }
  }

  // 开始新回合
  private async startRound(): Promise<void> {
    this.logic.prepareNextRound();

    // 更新UI
    this.updateUI();

    // 显示回合开始提示
    await this.roundTip.timeShow(`第 ${this.round} 回合 开始！`);
    //await this.showTip(`第 ${this.round} 回合 开始！`);

    // 进入手型选择阶段
    this.isProcessing = false;
    this.onIsProcessingUpdate(this.isProcessing);
    this.setPhase(CombatPhase.HAND_SHAPE);
    const controller = await this.roundTip.controllerShow("双方选择手型");


    // 怪物自动选择手型
    const monsterShape = this.logic.generateMonsterHandShape();
    this.logic.setMonsterHandShape(monsterShape);
    this.onLogAdd(`${this.getMonsterName()}选定的手型是：${monsterShape}`);
    this.updateUI();

    // 等待双方都选择完成
    await this.waitForCondition(() => this.logic.canProceedToHeartCards());
    await controller.finish();
    await this.proceedToHeartCards();
  }

  // 玩家选择初始手型
  async selectPlayerHandShape(shape: string): Promise<boolean> {
    if (this.phase !== CombatPhase.HAND_SHAPE || this.isProcessing) return false;
    this.isProcessing = true;

    try {
      if (!this.logic.setPlayerHandShape(shape)) {
        this.onLogAdd('手型选择无效');
        return false;
      }

      this.onLogAdd(`你选定的手型是：${shape}`);
      this.updateUI();

      return true;
    } finally {
      this.isProcessing = false;
    }
  }

  // 过渡到心牌阶段
  private async proceedToHeartCards(): Promise<void> {
    await this.roundTip.timeShow('双方手型选择完毕');

    this.isProcessing = false;
    this.onIsProcessingUpdate(this.isProcessing);
    this.setPhase(CombatPhase.HEART_CARD);
    const controller = await this.roundTip.controllerShow('双方选择心牌');

    // 怪物自动选择心牌
    const monsterIndex = this.logic.generateMonsterHeartCard();
    if (monsterIndex >= 0) {
      this.logic.setMonsterHeartCard(monsterIndex);
      this.onLogAdd(`${this.getMonsterName()}选择了心牌`);
      this.updateUI();
    }

    // 等待双方都选择完成
    await this.waitForCondition(() => this.logic.canProceedToFinalShape());
    await controller.finish();
    await this.proceedToFinalShape();

  }

  // 玩家选择心牌
  async selectPlayerHeartCard(index: number): Promise<boolean> {
    if (this.phase !== CombatPhase.HEART_CARD || this.isProcessing) return false;

    this.isProcessing = true;
    try {
      if (!this.logic.setPlayerHeartCard(index)) {
        this.onLogAdd('心牌选择无效');
        return false;
      }

      this.onLogAdd(`你选择了第 ${index + 1} 张心牌`);
      this.updateUI();

      return true;
    } finally {
      this.isProcessing = false;
    }
  }

  // 过渡到最终手型阶段
  private async proceedToFinalShape(): Promise<void> {
    await this.roundTip.timeShow('双方心牌选择完毕');

    this.isProcessing = false;
    this.onIsProcessingUpdate(this.isProcessing)
    this.setPhase(CombatPhase.FINAL_SHAPE);

    // 更新可用手型
    const available = this.logic.getAvailableHandShapes('player');
    this.onLogAdd(`你的可用手型：${available.join('、')}`);
    this.updateUI();
    const controller = await this.roundTip.controllerShow('请选择最终手型');

    // 怪物自动选择最终手型
    const monsterFinal = this.logic.generateMonsterFinalShape();
    this.logic.setMonsterFinalShape(monsterFinal);
    this.onLogAdd(`${this.getMonsterName()}最终手型：${monsterFinal}`);
    this.updateUI();

    // 等待双方都选择完成
    await this.waitForCondition(() => this.logic.canProceedToSettlement());
    await controller.finish();
    await this.settleRound();
  }

  // 玩家选择最终手型
  async selectPlayerFinalShape(shape: string): Promise<boolean> {
    if (this.phase !== CombatPhase.FINAL_SHAPE || this.isProcessing) return false;

    this.isProcessing = true;
    try {
      if (!this.logic.setPlayerFinalShape(shape)) {
        this.onLogAdd('最终手型选择无效');
        return false;
      }

      this.onLogAdd(`你的最终手型：${shape}`);
      this.updateUI();

      return true;
    } finally {
      this.isProcessing = false;
    }
  }

  // 回合结算
  private async settleRound(): Promise<void> {
    this.setPhase(CombatPhase.SETTLEMENT);

    const result = this.logic.getRoundResult();
    const isPlayerWin = result.winner;

    // 显示对决
    await this.roundTip.timeShow(
      `${this.getPlayerName()} ${result.playerFinalShape} VS ${result.monsterFinalShape} ${this.getMonsterName()}`,
    );

    // 判定胜负
    let tipText = '';
    if (isPlayerWin === true) {
      tipText = '我方胜出！';
    } else if (isPlayerWin === false) {
      tipText = '对方胜出！';
    } else {
      tipText = '平局！';
    }

    // 更新分数
    const GeneratedDestructObj = this.logic.addScoreAndCheckEnd(isPlayerWin);  // { winner, isEnd }
    const winner = GeneratedDestructObj.winner;
    const isEnd = GeneratedDestructObj.isEnd;
    this.updateUI();

    await this.roundTip.timeShow(tipText);

    if (isEnd) {
      await this.endCombat(winner);
    } else {
      this.round++;
      await this.roundTip.timeShow(`进入第 ${this.round} 回合`);
      await this.startRound();
    }
  }

  // 结束战斗
  private async endCombat(winner: string | null): Promise<void> {
    this.setPhase(CombatPhase.END);

    if (winner === 'player') {
      await this.roundTip.timeShow('战斗胜利！');
      this.onCombatEnd('你', this.getMonsterName());
    } else if (winner === 'monster') {
      await this.roundTip.timeShow('战斗失败...');
      this.onCombatEnd(this.getMonsterName(), '你');
    } else {
      // 平局（理论上不会发生）
      await this.roundTip.timeShow('平局！');
      this.onCombatEnd('无', '无');
    }
  }

  // === 辅助方法 ===

  private getMonsterName(): string {
    return '对手';
  }

  private getPlayerName(): string {
    return '你';
  }

  private async waitForCondition(
    condition: () => boolean,
    interval: number = 100
  ): Promise<void> {
    return new Promise<void>((resolve: () => void) => {
      const check = (): void => {
        if (condition()) {
          resolve();
        } else {
          setTimeout(check, interval);
        }
      };
      check();
    });
  }

  private setPhase(phase: CombatPhase): void {
    this.phase = phase;
    this.onStateChange(phase);
  }

  private updateUI(): void {
    this.onScoreUpdate(this.logic.getPlayerScore(), this.logic.getMonsterScore());
    this.onCardUpdate(this.logic.getPlayerCards(), this.logic.getMonsterCards());
  }

  private sleep(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  // === 重置 ===
  reset(): void {
    this.isProcessing = false;
    this.round = 1;
    this.phase = CombatPhase.IDLE;
    this.roundTip = new RoundTip(() => this.onTipChange);
    this.logic.resetCombat();
    this.updateUI();
    this.onTipChange('', false);
  }
}