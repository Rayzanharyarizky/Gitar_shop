import { Response } from "express";
import db from "../config/db";
import { AuthRequest } from "../middlewares/auth";

// User membuat pesanan (QRIS / COD)
export const createOrder = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user.id;
    const { guitar_id, quantity, payment_method, shipping_address } = req.body;

    if (!["QRIS", "COD"].includes(payment_method)) {
      return res
        .status(400)
        .json({ message: "Metode pembayaran hanya QRIS atau COD" });
    }

    const [guitars]: any = await db.query(
      "SELECT * FROM guitars WHERE id = ?",
      [guitar_id],
    );
    if (guitars.length === 0)
      return res.status(404).json({ message: "Gitar tidak ditemukan" });

    const guitar = guitars[0];
    if (guitar.stock < quantity) {
      return res.status(400).json({ message: "Stok gitar tidak mencukupi" });
    }

    const totalPrice = Number(guitar.price) * Number(quantity);

    await db.query(
      "INSERT INTO orders (user_id, guitar_id, quantity, total_price, payment_method, shipping_address) VALUES (?, ?, ?, ?, ?, ?)",
      [
        userId,
        guitar_id,
        quantity,
        totalPrice,
        payment_method,
        shipping_address,
      ],
    );

    // Kurangi stok gitar
    await db.query("UPDATE guitars SET stock = stock - ? WHERE id = ?", [
      quantity,
      guitar_id,
    ]);

    res
      .status(201)
      .json({ message: "Pesanan berhasil dibuat", total_price: totalPrice });
  } catch (error) {
    res.status(500).json({ message: "Gagal membuat pesanan", error });
  }
};

// User melihat riwayat pesanannya sendiri
export const getMyOrders = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user.id;
    const [rows] = await db.query(
      `SELECT orders.*, guitars.name AS guitar_name, guitars.image_url, guitars.price AS unit_price
       FROM orders
       JOIN guitars ON orders.guitar_id = guitars.id
       WHERE orders.user_id = ?
       ORDER BY orders.created_at DESC`,
      [userId],
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil riwayat pesanan", error });
  }
};

// Admin melihat semua pesanan dari seluruh user
export const getAllOrders = async (_req: AuthRequest, res: Response) => {
  try {
    const [rows] = await db.query(
      `SELECT orders.*, users.name AS user_name, users.email AS user_email,
              guitars.name AS guitar_name, guitars.image_url
       FROM orders
       JOIN users ON orders.user_id = users.id
       JOIN guitars ON orders.guitar_id = guitars.id
       ORDER BY orders.created_at DESC`,
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil semua pesanan", error });
  }
};

// Admin mengkonfirmasi / mengubah status pesanan
export const updateOrderStatus = async (req: AuthRequest, res: Response) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    await db.query("UPDATE orders SET status = ? WHERE id = ?", [status, id]);
    res.json({ message: `Status pesanan berhasil diubah menjadi ${status}` });
  } catch (error) {
    res.status(500).json({ message: "Gagal mengubah status pesanan", error });
  }
};

// Admin melihat daftar semua user
export const getAllUsers = async (_req: AuthRequest, res: Response) => {
  try {
    const [rows] = await db.query(
      "SELECT id, name, email, role, created_at FROM users ORDER BY created_at DESC",
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Gagal mengambil daftar user", error });
  }
};
