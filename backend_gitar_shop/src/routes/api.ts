import express from "express";
import {
  register,
  login,
  getAllUsers,
  getProfile,
  updateProfile,
} from "../controllers/authController";
import {
  getGuitars,
  addGuitar,
  getGuitarById,
  updateGuitar,
  deleteGuitar,
} from "../controllers/guitarController";
import {
  createOrder,
  getMyOrders,
  getAllOrders,
  updateOrderStatus,
} from "../controllers/orderController";
import { verifyToken, isAdmin } from "../middlewares/auth";
import { upload, uploadProfileImage } from "../middlewares/upload";

const router = express.Router();



router.get("/", getGuitars);


router.post("/register", register);
router.post("/login", login);

router.get("/profile", verifyToken, getProfile);
router.put(
  "/profile",
  verifyToken,
  uploadProfileImage,
  updateProfile,
);

// User Routes (Admin Only) - Lihat semua data user
router.get("/users", verifyToken, isAdmin, getAllUsers);

// Guitar catalog and details are public; mutations remain admin-only.
router.get("/guitars", getGuitars);
router.get("/guitars/:id", getGuitarById);

// Guitar Routes (Admin Only) - Tambah, update, dan hapus gitar
router.post(
  "/guitars",
  verifyToken,
  isAdmin,
  upload.single("image"),
  addGuitar,
);
router.put(
  "/guitars/:id",
  verifyToken,
  isAdmin,
  upload.single("image"),
  updateGuitar,
);
router.delete("/guitars/:id", verifyToken, isAdmin, deleteGuitar);

// Order Routes (User) - Buat pesanan & lihat riwayat sendiri
router.post("/orders", verifyToken, createOrder);
router.get("/orders/my", verifyToken, getMyOrders);

// Order Routes (Admin Only) - Lihat semua pesanan & konfirmasi status
router.get("/orders", verifyToken, isAdmin, getAllOrders);
router.put("/orders/:id/status", verifyToken, isAdmin, updateOrderStatus);

export default router;
