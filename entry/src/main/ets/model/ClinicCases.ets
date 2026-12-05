export type CaseId = 'lin' | 'zhou' | 'chen' | 'an';
export type GuidePath = 'verify' | 'visual';

export interface SolveStep {
  label: string;
  detail: string;
  isErrorStep: boolean;
  hint: string;
}

export interface VisualChip {
  text: string;
  highlight: boolean;
}

export interface GuideContent {
  methodTitle: string;
  subtitle: string;
  headline: string;
  summary: string;
  chips: VisualChip[];
  expandedSummary: string;
  conclusion: string;
}

export interface ReviewOption {
  label: string;
  isCorrect: boolean;
  feedback: string;
}

export interface ClinicCase {
  id: CaseId;
  indexLabel: string;
  studentName: string;
  topic: string;
  shortTag: string;
  quote: string;
  problem: string;
  wrongAnswer: string;
  steps: SolveStep[];
  verifyButtonLabel: string;
  visualButtonLabel: string;
  verifyGuide: GuideContent;
  visualGuide: GuideContent;
  reviewQuestion: string;
  reviewOptions: ReviewOption[];
  takeaway: string;
}

export const CLINIC_CASES: ClinicCase[] = [
  {
    id: 'lin',
    indexLabel: '第 1 题 · 乘法分配律',
    studentName: '小林',
    topic: '乘法分配律',
    shortTag: '漏乘常数项',
    quote: '“括号外的 2，只乘前面的 x 就可以了吧？”',
    problem: '展开 2(x + 3)',
    wrongAnswer: '小林写成：2x + 3',
    steps: [
      {
        label: '步骤 1',
        detail: '把括号外的 2 乘第一项 x，得到 2x',
        isErrorStep: false,
        hint: '这一步是对的：2 乘 x 确实等于 2x。再看看后面那一项怎么处理的？'
      },
      {
        label: '步骤 2',
        detail: '直接把后面的 + 3 抄下来，写成 2x + 3',
        isErrorStep: true,
        hint: '找对了！括号外的 2 忘记乘常数项 3 了。'
      }
    ],
    verifyButtonLabel: '代个数字试算（取 x = 0）',
    visualButtonLabel: '把 2(x + 3) 拆成两组来看',
    verifyGuide: {
      methodTitle: '讲法一 · 特值试算检验',
      subtitle: '代入 x = 0，直接比一比两边结果',
      headline: '当 x = 0 时，原式 = 6，错解 = 3',
      summary: '原式 2 × (0 + 3) = 6，而小林的 2 × 0 + 3 = 3。',
      chips: [
        { text: '原式 = 6', highlight: true },
        { text: '≠', highlight: false },
        { text: '错解 = 3', highlight: false }
      ],
      expandedSummary: '结果差了 3，正好是漏乘的那个 3（本来应该是 2 个 3 相加等于 6）。',
      conclusion: '代入一个简单数字，马上就能查出有没有漏乘。'
    },
    visualGuide: {
      methodTitle: '讲法二 · 分组拆解图示',
      subtitle: '乘以 2 的意思，就是把整组 (x + 3) 拿两份',
      headline: '两组 (x + 3) 相加',
      summary: '每份里面都有一个 x 和一个 3，两份合起来一共是 2 个 x 和 2 个 3。',
      chips: [
        { text: 'x + 3', highlight: true },
        { text: '+', highlight: false },
        { text: 'x + 3', highlight: true }
      ],
      expandedSummary: '(x + x) + (3 + 3) = 2x + 6，常数项 3 也要跟着翻倍。',
      conclusion: '括号外的因数要分别乘括号里的每一项，不能只照顾第一项。'
    },
    reviewQuestion: '帮小林选出 3(y + 4) 的正确展开结果：',
    reviewOptions: [
      {
        label: '3y + 4',
        isCorrect: false,
        feedback: '只把 3 乘给了 y，常数项 4 还是忘了乘 3。'
      },
      {
        label: '3y + 12',
        isCorrect: true,
        feedback: '完全正确！3 分别乘了 y 和 4（3 × 4 = 12）。'
      },
      {
        label: '3y + 7',
        isCorrect: false,
        feedback: '括号外是乘法，3 和 4 应该相乘得 12，不是相加得 7。'
      }
    ],
    takeaway: '括号外有因数时，括号里的每一项都要分别相乘，常数项别落下。'
  },
  {
    id: 'zhou',
    indexLabel: '第 2 题 · 去括号符号',
    studentName: '小周',
    topic: '去括号',
    shortTag: '符号漏反转',
    quote: '“括号前面有减号，我只把 x 改成了减 x。”',
    problem: '化简 8 - (x - 2)',
    wrongAnswer: '小周写成：8 - x - 2',
    steps: [
      {
        label: '步骤 1',
        detail: '看到括号前有减号，把括号里的 x 改写成 -x',
        isErrorStep: false,
        hint: '第一项的符号改对了，再检查一下括号里的 -2 后来变成什么了？'
      },
      {
        label: '步骤 2',
        detail: '把后面的 -2 原封不动抄出来，得到 8 - x - 2',
        isErrorStep: true,
        hint: '找对了！减去一个负数应该变成加，-2 忘记变号了。'
      }
    ],
    verifyButtonLabel: '代个数字试算（取 x = 0）',
    visualButtonLabel: '拆开看括号前减号的作用',
    verifyGuide: {
      methodTitle: '讲法一 · 特值试算检验',
      subtitle: '代入 x = 0，看看减括号到底减掉了多少',
      headline: '当 x = 0 时，原式 = 10，错解 = 6',
      summary: '原式 8 - (0 - 2) = 8 - (-2) = 10，而 8 - 0 - 2 = 6。',
      chips: [
        { text: '原式 = 10', highlight: true },
        { text: '≠', highlight: false },
        { text: '错解 = 6', highlight: false }
      ],
      expandedSummary: '把 +2 错抄成 -2，一正一负差了 4。',
      conclusion: '减去“欠着的 2”等价于多出 2，所以总和变大而不是变小。'
    },
    visualGuide: {
      methodTitle: '讲法二 · 符号反转拆解',
      subtitle: '括号前的减号，相当于把括号内每一项都取相反数',
      headline: '去掉 -(x - 2)',
      summary: '括号里的正 x 变成负 x，负 2 变成正 2。',
      chips: [
        { text: '−x', highlight: true },
        { text: '+', highlight: false },
        { text: '2', highlight: true }
      ],
      expandedSummary: '接回前面的 8：8 - x + 2 = 10 - x。',
      conclusion: '括号前是减号时，去掉括号和减号，里面所有项的符号都要一起反转。'
    },
    reviewQuestion: '帮小周选出 10 - (y - 3) 的正确化简结果：',
    reviewOptions: [
      {
        label: '7 - y',
        isCorrect: false,
        feedback: '只改变了 y 的符号，-3 没有变成 +3（错算成了 10 - 3）。'
      },
      {
        label: '13 + y',
        isCorrect: false,
        feedback: '括号里的 y 本来是正的，前面有减号，去掉括号后应变成 -y。'
      },
      {
        label: '13 - y',
        isCorrect: true,
        feedback: '完全正确！y 变成 -y，-3 变成 +3，合起来就是 13 - y。'
      }
    ],
    takeaway: '括号前面是减号，去掉括号和减号后，括号里每一项都要变号。'
  },
  {
    id: 'chen',
    indexLabel: '第 3 题 · 解方程移项',
    studentName: '小陈',
    topic: '移项变号',
    shortTag: '移项忘变号',
    quote: '“把未知数搬到左边、数字搬到右边，直接搬过去就行吧？”',
    problem: '解方程 3x - 5 = x + 7',
    wrongAnswer: '小陈写成：3x + x = 7 - 5',
    steps: [
      {
        label: '步骤 1',
        detail: '确定方向：含 x 的项集中到等号左边，常数集中到等号右边',
        isErrorStep: false,
        hint: '整理方向是对的，再仔细看看跨过等号之后符号有没有变化？'
      },
      {
        label: '步骤 2',
        detail: '直接把右边的 +x 和左边的 -5 挪过去，写成 3x + x = 7 - 5',
        isErrorStep: true,
        hint: '找对了！跨过等号“移项”时，+x 没变成 -x，-5 也没变成 +5。'
      }
    ],
    verifyButtonLabel: '算出结果代回验算',
    visualButtonLabel: '用天平两边同加减来看',
    verifyGuide: {
      methodTitle: '讲法一 · 方程验算检验',
      subtitle: '把错解算出的数代回原方程，马上露馅',
      headline: '错解得 x = 0.5，两边不相等',
      summary: '由 4x = 2 算出 x = 0.5；代回原式左边 = -3.5，右边 = 7.5。',
      chips: [
        { text: '左边 = -3.5', highlight: false },
        { text: '≠', highlight: false },
        { text: '右边 = 7.5', highlight: true }
      ],
      expandedSummary: '正确移项是 3x - x = 7 + 5，得 2x = 12，即 x = 6（两边都等于 13）。',
      conclusion: '解完方程花 5 秒代回原式验算，就能发现移项符号错误。'
    },
    visualGuide: {
      methodTitle: '讲法二 · 等式天平拆解',
      subtitle: '“移项”其实是等号两边同时做加减，天平才平衡',
      headline: '两边同时减 x，再同时加 5',
      summary: '为了消掉右边的 +x，两边都要减 x；为了消掉左边的 -5，两边都要加 5。',
      chips: [
        { text: '3x - x', highlight: true },
        { text: '=', highlight: false },
        { text: '7 + 5', highlight: true }
      ],
      expandedSummary: '于是左边剩下 2x，右边等于 12，解得 x = 6。',
      conclusion: '移项不是凭空搬家，每跨过一次等号就要变成相反的符号。'
    },
    reviewQuestion: '把方程 4y - 3 = y + 9 正确移项后，应该得到：',
    reviewOptions: [
      {
        label: '4y - y = 9 + 3',
        isCorrect: true,
        feedback: '完全正确！右边的 +y 移到左边变 -y，左边的 -3 移到右边变 +3。'
      },
      {
        label: '4y + y = 9 - 3',
        isCorrect: false,
        feedback: '两项跨过等号都没有变号，正好和正确方向相反。'
      },
      {
        label: '4y - y = 9 - 3',
        isCorrect: false,
        feedback: 'y 变号对了，但左边的 -3 移到右边时忘了变成 +3。'
      }
    ],
    takeaway: '移项就像过等号桥，跨过等号的那一项一定要变号。'
  },
  {
    id: 'an',
    indexLabel: '第 4 题 · 方程去分母',
    studentName: '小安',
    topic: '去分母',
    shortTag: '漏乘整数项',
    quote: '“方程两边乘以 2 把分母消掉，整数 1 没有分母不用管吧？”',
    problem: '解方程 (x + 1) / 2 + 1 = 3',
    wrongAnswer: '小安写成：x + 1 + 1 = 6',
    steps: [
      {
        label: '步骤 1',
        detail: '找公分母 2，准备把方程两边同时乘以 2 去掉分母',
        isErrorStep: false,
        hint: '找公分母 2 是对的，再看看是不是每一项都真的乘了 2？'
      },
      {
        label: '步骤 2',
        detail: '分数变成 x + 1，右边变成 6，但中间的 +1 没乘 2，写成 x + 1 + 1 = 6',
        isErrorStep: true,
        hint: '找对了！单独的常数项 +1 也要乘以 2，不能被跳过。'
      }
    ],
    verifyButtonLabel: '算出结果代回验算',
    visualButtonLabel: '给方程每一项公平乘 2',
    verifyGuide: {
      methodTitle: '讲法一 · 方程验算检验',
      subtitle: '用错解算出来的 x 代回原题，看看是否成立',
      headline: '错解得 x = 4，代回左边 = 3.5 ≠ 3',
      summary: '由 x + 2 = 6 得 x = 4；代回原式 (4 + 1) / 2 + 1 = 3.5，不等于 3。',
      chips: [
        { text: '左边 = 3.5', highlight: false },
        { text: '≠', highlight: false },
        { text: '右边 = 3', highlight: true }
      ],
      expandedSummary: '如果 +1 也乘了 2，方程是 x + 1 + 2 = 6，解得 x = 3（左边正好等于 3）。',
      conclusion: '去分母后哪怕漏乘一个小小的 +1，解出来的根也会偏差。'
    },
    visualGuide: {
      methodTitle: '讲法二 · 逐项公平放大',
      subtitle: '整条等式乘 2，意思是左边和右边“每一块”都翻倍',
      headline: '三块内容都要乘以 2',
      summary: '分数块乘 2 约掉分母，单独的 +1 乘 2 变成 +2，右边的 3 乘 2 变成 6。',
      chips: [
        { text: 'x + 1', highlight: true },
        { text: '+  2  =', highlight: true },
        { text: '6', highlight: true }
      ],
      expandedSummary: '合并得 x + 3 = 6，所以 x = 3。',
      conclusion: '去分母时记住“人人有份”，没有分母的常数项同样要乘公分母。'
    },
    reviewQuestion: '把方程 (y - 2) / 3 + 2 = 4 两边同时乘以 3 去分母，正确变形是：',
    reviewOptions: [
      {
        label: 'y - 2 + 2 = 12',
        isCorrect: false,
        feedback: '分数和右边 4 都乘了 3，但中间的整数项 +2 漏乘了 3。'
      },
      {
        label: 'y - 2 + 6 = 12',
        isCorrect: true,
        feedback: '完全正确！分数约掉分母得 y - 2，常数项 2×3=6，右边 4×3=12。'
      },
      {
        label: '3y - 6 + 6 = 4',
        isCorrect: false,
        feedback: '分数乘 3 约去分母后是 y - 2，不用再乘分子，且右边的 4 忘了乘 3。'
      }
    ],
    takeaway: '去分母要公平，等式两边每一项（包括单独的整数项）都要乘公分母。'
  }
];

export function getCaseById(caseId: string): ClinicCase | undefined {
  for (let i = 0; i < CLINIC_CASES.length; i += 1) {
    if (CLINIC_CASES[i].id === caseId) {
      return CLINIC_CASES[i];
    }
  }
  return undefined;
}
