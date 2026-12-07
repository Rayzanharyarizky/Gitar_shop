import { z } from "zod";

export const guitarSchema = z.object({
  name: z.string().trim().min(3, "Nama gitar minimal 3 karakter"),
  category_id: z.coerce.number().int().positive(),
  price: z.coerce.number().finite().positive(),
  stock: z.coerce.number().int().nonnegative(),
  specifications: z.string().optional().default("-"),
  description: z.string().optional(),
});
