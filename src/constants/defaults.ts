import type { CategoryItem, AccountItem, RizKharjRootState } from '../types';
import { todayISO, getCurrentYearMonth, jalaliToISO } from '../utils/jalali';

export const DEFAULT_CATEGORIES: CategoryItem[] = [
  // Expense Categories
  { id: 'food', fa: 'خوراک و رستوران', en: 'Food & Dining', type: 'expense', icon: 'Utensils', color: '#eb6834' },
  { id: 'food_groceries', parent: 'food', fa: 'سوپرمارکت و میوه', en: 'Groceries & Produce', icon: 'ShoppingBag', color: '#eb6834' },
  { id: 'food_dining', parent: 'food', fa: 'رستوران و کافه', en: 'Restaurant & Cafe', icon: 'Coffee', color: '#eb6834' },
  { id: 'home', fa: 'مسکن و خانه', en: 'Housing & Home', type: 'expense', icon: 'Home', color: '#2a78d6' },
  { id: 'home_rent', parent: 'home', fa: 'اجاره و رهن', en: 'Rent & Mortgage', icon: 'Key', color: '#2a78d6' },
  { id: 'home_bills', parent: 'home', fa: 'قبوض آب، برق، گاز', en: 'Utilities', icon: 'Zap', color: '#2a78d6' },
  { id: 'home_net', parent: 'home', fa: 'اینترنت و تلفن', en: 'Internet & Phone', icon: 'Wifi', color: '#2a78d6' },
  { id: 'transport', fa: 'خودرو و حمل و نقل', en: 'Transport', type: 'expense', icon: 'Car', color: '#1baf7a' },
  { id: 'transport_fuel', parent: 'transport', fa: 'بنزین و گاز', en: 'Fuel', icon: 'Fuel', color: '#1baf7a' },
  { id: 'transport_taxi', parent: 'transport', fa: 'اسنپ و تپسی', en: 'Ride-hailing & Taxi', icon: 'Navigation', color: '#1baf7a' },
  { id: 'shopping', fa: 'خرید و پوشاک', en: 'Shopping & Apparel', type: 'expense', icon: 'Shirt', color: '#e87ba4' },
  { id: 'health', fa: 'پزشکی و سلامت', en: 'Health & Medical', type: 'expense', icon: 'HeartPulse', color: '#e34948' },
  { id: 'entertainment', fa: 'تفریح و سرگرمی', en: 'Entertainment', type: 'expense', icon: 'Film', color: '#eda100' },
  { id: 'other_exp', fa: 'سایر هزینه‌ها', en: 'Other Expenses', type: 'expense', icon: 'MoreHorizontal', color: '#8A9793' },

  // Income Categories
  { id: 'salary', fa: 'حقوق و پاداش', en: 'Salary & Bonus', type: 'income', icon: 'Briefcase', color: '#157F65' },
  { id: 'freelance', fa: 'پروژه‌ای و فریلنس', en: 'Freelance & Projects', type: 'income', icon: 'Laptop', color: '#2F6FE4' },
  { id: 'investment', fa: 'سود بانکی و بورس', en: 'Interest & Investments', type: 'income', icon: 'TrendingUp', color: '#7A4FBF' },
  { id: 'gift_income', fa: 'هدیه و کمک', en: 'Gifts & Grants', type: 'income', icon: 'Gift', color: '#D9822B' }
];

export const DEFAULT_ACCOUNTS: AccountItem[] = [
  { id: 'acc_main', name: 'کارت بانک سامان (اصلی)', type: 'card', initial: 14500000, currency: 'IRT', color: '#2563eb', icon: 'CreditCard' },
  { id: 'acc_pasargad', name: 'بانک پاسارگاد (حقوق)', type: 'bank', initial: 38200000, currency: 'IRT', color: '#059669', icon: 'Building2' },
  { id: 'acc_wallet', name: 'کیف پول نقد', type: 'cash', initial: 1250000, currency: 'IRT', color: '#d97706', icon: 'Wallet' },
  { id: 'acc_savings', name: 'صندوق پس‌انداز طلا', type: 'savings', initial: 45000000, currency: 'IRT', color: '#7c3aed', icon: 'PiggyBank' }
];

export function getInitialState(): RizKharjRootState {
  const curJ = getCurrentYearMonth(true);
  const monthKey = `${curJ.y}-${curJ.m < 10 ? '0' + curJ.m : curJ.m}`;

  return {
    meta: {
      v: 7,
      firstUse: 0,
      updatedAt: Date.now(),
      onboardingDone: false,
      settings: {
        lang: 'fa',
        currency: 'IRT',
        calendar: 'jalali',
        budget: 25000000, // 25 million Toman monthly budget
        weeklyBudget: 6000000,
        rates: { USD: 720000, EUR: 780000 },
        pin: '',
        backupReminder: 'weekly',
        theme: 'system',
        accent: 'green'
      },
      categories: DEFAULT_CATEGORIES,
      accounts: DEFAULT_ACCOUNTS,
      budgets: {
        food: 9000000,
        home: 6000000,
        transport: 4000000,
        shopping: 3500000
      },

      recurring: [
        {
          id: 'rec_rent',
          type: 'expense',
          amount: 5500000,
          catId: 'home_rent',
          accId: 'acc_pasargad',
          freq: 'monthly',
          day: 1,
          leadDays: 3,
          confirmBefore: true,
          paused: false,
          last: ''
        },
        {
          id: 'rec_net',
          type: 'expense',
          amount: 450000,
          catId: 'home_net',
          accId: 'acc_main',
          freq: 'monthly',
          day: 15,
          leadDays: 1,
          confirmBefore: true,
          paused: false,
          last: ''
        }
      ],
      loans: [
        {
          id: 'ln_housing',
          name: 'وام خرید مسکن (بانک مسکن)',
          principal: 200000000,
          payment: 4800000,
          months: 60,
          paid: 14,
          next: todayISO(),
          accId: 'acc_pasargad',
          makeRule: true
        },
        {
          id: 'ln_resalat',
          name: 'وام قرض‌الحسنه رسالت',
          principal: 50000000,
          payment: 2500000,
          months: 24,
          paid: 8,
          next: todayISO(),
          accId: 'acc_main',
          makeRule: false
        }
      ],
      people: [
        { id: 'p_reza', name: 'رضا علوی', initial: 3000000 },
        { id: 'p_sara', name: 'سارا احمدی', initial: -1500000 }
      ],
      goals: [
        { id: 'g_travel', name: 'سفر تفریحی شمال', target: 20000000, saved: 8500000, deadline: jalaliToISO(curJ.y, 12, 25), icon: 'Palmtree', color: '#0ea5e9' },
        { id: 'g_laptop', name: 'ارتقای لپ‌تاپ', target: 75000000, saved: 32000000, deadline: jalaliToISO(curJ.y + 1, 3, 1), icon: 'Laptop', color: '#8b5cf6' }
      ],
      assets: [
        { id: 'ast_gold', name: 'طلای ۱۸ عیار', qty: 12.5, unit: 'g', price: 4850000, cur: 'IRT' },
        { id: 'ast_coin', name: 'تمام سکه بهار آزادی', qty: 2, unit: 'coin', price: 54000000, cur: 'IRT' }
      ],
      sampleSeeded: true
    },
    tx: {
      [monthKey]: {
        items: [
          {
            id: 'tx_sample_1',
            type: 'income',
            amount: 35000000,
            date: todayISO(),
            note: 'واریز حقوق ماهیانه شرکت',
            accId: 'acc_pasargad',
            catId: 'salary'
          },
          {
            id: 'tx_sample_2',
            type: 'expense',
            amount: 1450000,
            date: todayISO(),
            note: 'خرید هفتگی شهروند',
            accId: 'acc_main',
            catId: 'food_groceries'
          },
          {
            id: 'tx_sample_3',
            type: 'expense',
            amount: 280000,
            date: todayISO(),
            note: 'کافه با دوستان',
            accId: 'acc_main',
            catId: 'food_dining'
          },
          {
            id: 'tx_sample_4',
            type: 'expense',
            amount: 95000,
            date: todayISO(),
            note: 'کرایه اسنپ رفت و برگشت',
            accId: 'acc_main',
            catId: 'transport_taxi'
          }
        ]
      }
    }
  };
}
