import { BudgetTier } from '@prisma/client';
import { Prisma } from '@prisma/client';

export function matchesBudget(price: Prisma.Decimal | number, budget?: BudgetTier | null): boolean {
  const p = typeof price === 'number' ? price : price.toNumber();
  if (!budget || budget === 'illimite') return true;
  if (budget === 'gratuit') return p === 0;
  if (budget === 'petit') return p <= 15;
  if (budget === 'confort') return p <= 30;
  return true;
}
