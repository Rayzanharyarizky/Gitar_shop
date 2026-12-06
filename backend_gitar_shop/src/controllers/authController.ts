import { Request, Response } from "express";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import db from "../config/db";
import cloudinary from "../config/cloudinary";
import { AuthRequest } from "../middlewares/auth";

// Lihat Semua User (Hanya Admin)
export const getAllUsers = async (req: Request, res: Response) => {
  try {
    // Kita mengecualikan password agar lebih aman saat data dikirim ke frontend
    const [rows] = await db.query(
      "SELECT id, name, email, role, profile_image_url, created_at FROM users",
    );
    res.json(rows);
  } catch (error) {
    res.status(500).json({ message: "Error mengambil data user", error });
  }
};

export const getProfile = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ message: "Sesi login tidak valid" });
    }

    const [rows]: any = await db.query(
      "SELECT id, name, email, role, profile_image_url, created_at FROM users WHERE id = ?",
      [userId],
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Profil tidak ditemukan" });
    }
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ message: "Gagal memuat profil", error });
  }
};

export const updateProfile = async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ message: "Sesi login tidak valid" });
    }

    const name =
      typeof req.body.name === "string" ? req.body.name.trim() : undefined;
    if (name !== undefined && !name) {
      return res.status(400).json({ message: "Nama tidak boleh kosong" });
    }
    if (!name && !req.file) {
      return res.status(400).json({ message: "Tidak ada perubahan profil" });
    }

    const [rows]: any = await db.query(
      "SELECT id, name, email, role, profile_image_url, created_at FROM users WHERE id = ?",
      [userId],
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Profil tidak ditemukan" });
    }

    let profileImageUrl: string | null = rows[0].profile_image_url;
    if (req.file) {
      const base64 = Buffer.from(req.file.buffer).toString("base64");
      const dataUri = `data:${req.file.mimetype};base64,${base64}`;
      const uploaded = await cloudinary.uploader.upload(dataUri, {
        folder: "gitar-shop/profiles",
        resource_type: "image",
      });
      profileImageUrl = uploaded.secure_url;
    }

    await db.query(
      "UPDATE users SET name = ?, profile_image_url = ? WHERE id = ?",
      [name ?? rows[0].name, profileImageUrl, userId],
    );

    res.json({
      ...rows[0],
      name: name ?? rows[0].name,
      profile_image_url: profileImageUrl,
    });
  } catch (error) {
    res.status(500).json({ message: "Gagal memperbarui profil", error });
  }
};

export const register = async (req: Request, res: Response) => {
  try {
    const { name, email, password } = req.body;
    if (
      typeof name !== "string" ||
      typeof email !== "string" ||
      typeof password !== "string" ||
      !name.trim() ||
      !email.trim() ||
      !password.trim()
    ) {
      return res.status(400).json({ message: "Semua field wajib diisi" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    await db.query(
      "INSERT INTO users (name, email, password) VALUES (?, ?, ?)",
      [name.trim(), email.trim(), hashedPassword],
    );
    res.status(201).json({ message: "Registrasi berhasil" });
  } catch (error: any) {
    if (error?.code === "ER_DUP_ENTRY") {
      return res.status(409).json({ message: "Email sudah terdaftar" });
    }
    res.status(500).json({ message: "Error server", error });
  }
};

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;
    const [rows]: any = await db.query("SELECT * FROM users WHERE email = ?", [
      email,
    ]);
    if (rows.length === 0)
      return res.status(404).json({ message: "User tidak ditemukan" });

    const user = rows[0];
    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword)
      return res.status(401).json({ message: "Password salah" });

    const token = jwt.sign(
      { id: user.id, role: user.role },
      process.env.JWT_SECRET as string,
      { expiresIn: "1d" },
    );
    res.json({ token, role: user.role, name: user.name });
  } catch (error) {
    res.status(500).json({ message: "Error server", error });
  }
};
