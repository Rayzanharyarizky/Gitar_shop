import multer from "multer";
import { NextFunction, Request, Response } from "express";

const storage = multer.memoryStorage();

export const upload = multer({
  storage,
  limits: {
    fileSize: 2 * 1024 * 1024, 
  },
  fileFilter: (_req, file, cb) => {
    const allowedTypes = ["image/jpeg", "image/png", "image/jpg", "image/webp"];
    if (allowedTypes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error("Format file harus berupa gambar (JPG, PNG, WEBP)"));
    }
  },
});

export const uploadImage = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  upload.single("image")(req, res, (error) => {
    if (!error) {
      return next();
    }

    if (
      error instanceof multer.MulterError &&
      error.code === "LIMIT_FILE_SIZE"
    ) {
      return res.status(413).json({ message: "Ukuran gambar maksimal 2 MB" });
    }

    return res.status(400).json({
      message: error instanceof Error ? error.message : "Upload gambar gagal",
    });
  });
};

export const uploadProfileImage = uploadImage;
