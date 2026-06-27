// models/CombatLogic.ets
export class CardData {
  value: string;
  isTrue: boolean;
  id: string;

  constructor(value: string, isTrue: boolean) {
    this.value = value;
    this.isTrue = isTrue;
    this.id = Math.floor(Math.random() * 10000).toString().padStart(4, '0');
  }
}

export interface RoundResult {
  playerHandShape: string;
  monsterHandShape: string;
  playerHeartCard: boolean;
  monsterHeartCard: boolean;
  playerFinalShape: string;
  monsterFinalShape: string;
  winner: boolean | null; // true: 玩家胜, false: 怪物胜, null: 平局
}

interface GeneratedTypeLiteralInterface {
  winner: string | null;
  isEnd: boolean;
}

export class CombatLogic {
  private playerScore: number = 0;
  private monsterScore: number = 0;
  private playerCards: CardData[] = [];
  private monsterCards: CardData[] = [];
  private playerHandShape: string = '';
  private monsterHandShape: string = '';
  private playerHeartCardSelected: boolean = false;  // 是否已选择
  private playerHeartCardValue: boolean = false;    // 心牌的实际值
  private monsterHeartCardValue: boolean = false;
  private playerFinalShape: string = '';
  private monsterFinalShape: string = '';
  private maxScore: number = 2;

  // 初始化牌组
  initCards(): void {
    const cardData = [
      new CardData('真', true),
      new CardData('真', true),
      new CardData('真', true),
      new CardData('假', false),
      new CardData('假', false)
    ];
    // 深拷贝
    this.playerCards = cardData.map(c => new CardData(c.value, c.isTrue));
    this.monsterCards = cardData.map(c => new CardData(c.value, c.isTrue));
    this.resetRoundState();
  }

  // 重置回合状态
  private resetRoundState(): void {
    this.playerHandShape = '';
    this.monsterHandShape = '';
    this.playerHeartCardValue = false;
    this.monsterHeartCardValue = false;
    this.playerFinalShape = '';
    this.monsterFinalShape = '';
  }

  // 重置整个战斗
  resetCombat(): void {
    this.playerScore = 0;
    this.monsterScore = 0;
    this.initCards();
  }

  // Getter方法
  getPlayerCards(): CardData[] { return this.playerCards; }
  getMonsterCards(): CardData[] { return this.monsterCards; }
  getPlayerScore(): number { return this.playerScore; }
  getMonsterScore(): number { return this.monsterScore; }
  getPlayerHandShape(): string { return this.playerHandShape; }
  getMonsterHandShape(): string { return this.monsterHandShape; }
  getPlayerHeartCard(): boolean | undefined { return this.playerHeartCardSelected ? this.playerHeartCardValue : undefined; }
  getMonsterHeartCard(): boolean { return this.monsterHeartCardValue; }
  getMaxScore(): number { return this.maxScore; }

  // 检查是否还有心牌
  hasPlayerCards(): boolean { return this.playerCards.length > 0; }
  hasMonsterCards(): boolean { return this.monsterCards.length > 0; }

  // 获取当前回合进度
  getRoundProgress(): string {
    if (!this.playerHandShape) return '等待选择手型';
    if (!this.monsterHandShape) return '对手选择手型中';
    if (!this.playerHeartCardValue && this.hasPlayerCards()) return '等待选择心牌';
    if (!this.monsterHeartCardValue && this.hasMonsterCards()) return '对手选择心牌中';
    if (!this.playerFinalShape) return '等待选择最终手型';
    if (!this.monsterFinalShape) return '对手选择最终手型中';
    return '结算中';
  }

  // === 步骤3：双方选择初始手型 ===
  setPlayerHandShape(shape: string): boolean {
    if (this.playerHandShape) return false;
    if (!['剪刀', '石头', '布'].includes(shape)) return false;
    this.playerHandShape = shape;
    return true;
  }

  setMonsterHandShape(shape: string): boolean {
    if (this.monsterHandShape) return false;
    if (!['剪刀', '石头', '布'].includes(shape)) return false;
    this.monsterHandShape = shape;
    return true;
  }

  // 随机生成怪物手型
  generateMonsterHandShape(): string {
    const shapes = ['剪刀', '石头', '布'];
    return shapes[Math.floor(Math.random() * shapes.length)];
  }

  // === 步骤4：双方选择心牌 ===
  setPlayerHeartCard(index: number): boolean {
    if (this.playerHeartCardSelected) return false;
    if (index < 0 || index >= this.playerCards.length) return false;
    this.playerHeartCardValue = this.playerCards[index].isTrue;
    this.playerHeartCardSelected = true;
    this.playerCards.splice(index, 1);
    return true;
  }

  setMonsterHeartCard(index: number): boolean {
    if (this.monsterHeartCardValue) return false;
    if (index < 0 || index >= this.monsterCards.length) return false;
    this.monsterHeartCardValue = this.monsterCards[index].isTrue;
    this.monsterCards.splice(index, 1);
    return true;
  }

  // 随机选择怪物心牌
  generateMonsterHeartCard(): number {
    if (this.monsterCards.length === 0) return -1;
    return Math.floor(Math.random() * this.monsterCards.length);
  }

  // === 步骤5：计算可用手型 ===
  getAvailableHandShapes(participant: 'player' | 'monster'): string[] {
    const heartCard = participant === 'player' ? this.playerHeartCardValue : this.monsterHeartCardValue;
    const handShape = participant === 'player' ? this.playerHandShape : this.monsterHandShape;

    if (!handShape) return ['剪刀', '石头', '布'];

    // 真心牌：只能出报过的手型
    if (heartCard) {
      return [handShape];
    }
    // 假义牌：其他手型都可用
    return ['剪刀', '石头', '布'].filter(s => s !== handShape);
  }

  // === 步骤5：设置最终手型 ===
  setPlayerFinalShape(shape: string): boolean {
    if (this.playerFinalShape) return false;
    const available = this.getAvailableHandShapes('player');
    if (!available.includes(shape)) return false;
    this.playerFinalShape = shape;
    return true;
  }

  setMonsterFinalShape(shape: string): boolean {
    if (this.monsterFinalShape) return false;
    const available = this.getAvailableHandShapes('monster');
    if (!available.includes(shape)) return false;
    this.monsterFinalShape = shape;
    return true;
  }

  // 随机生成怪物最终手型
  generateMonsterFinalShape(): string {
    const available = this.getAvailableHandShapes('monster');
    return available[Math.floor(Math.random() * available.length)];
  }

  // === 回合结算 ===
  calculateRoundWinner(playerShape: string, monsterShape: string): boolean | null {
    const rps: Record<string, number> = { '剪刀': 0, '石头': 1, '布': 2 };
    const diff = (rps[playerShape] - rps[monsterShape] + 3) % 3;
    if (diff === 0) return null;
    return diff === 1; // true: 玩家胜, false: 怪物胜
  }

  // 添加分数并返回是否游戏结束
  addScoreAndCheckEnd(isPlayerWin: boolean | null): GeneratedTypeLiteralInterface {
    if (isPlayerWin === true) this.playerScore++;
    else if (isPlayerWin === false) this.monsterScore++;

    const winner = this.getWinner();
    return {
      winner: winner,
      isEnd: winner !== null
    };
  }

  getWinner(): string | null {
    if (this.playerScore >= this.maxScore) return 'player';
    if (this.monsterScore >= this.maxScore) return 'monster';
    return null;
  }

  // 获取完整的回合结果
  getRoundResult(): RoundResult {
    return {
      playerHandShape: this.playerHandShape,
      monsterHandShape: this.monsterHandShape,
      playerHeartCard: this.playerHeartCardValue,
      monsterHeartCard: this.monsterHeartCardValue,
      playerFinalShape: this.playerFinalShape,
      monsterFinalShape: this.monsterFinalShape,
      winner: this.playerFinalShape && this.monsterFinalShape ?
        this.calculateRoundWinner(this.playerFinalShape, this.monsterFinalShape) :
        null
    };
  }

  // 准备下一回合
  prepareNextRound(): void {
    this.resetRoundState();
    // 如果任意一方没有心牌了，重新发牌
    if (this.playerCards.length === 0 || this.monsterCards.length === 0) {
      this.initCards();
    }
  }

  // 检查是否可以进入下一阶段
  canProceedToHeartCards(): boolean {
    return !!this.playerHandShape && !!this.monsterHandShape;
  }

  canProceedToFinalShape(): boolean {
    if(this.playerHeartCardSelected){
      this.playerHeartCardSelected = false;
      return true;
    }
    return false;
  }

  canProceedToSettlement(): boolean {
    return !!this.playerFinalShape && !!this.monsterFinalShape;
  }

  // 判断是否所有选择已完成
  isRoundComplete(): boolean {
    return this.canProceedToSettlement();
  }
}