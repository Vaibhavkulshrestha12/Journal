import { createR2Client } from "@/lib/r2";
import { PutObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
import { getServerSession } from "next-auth";
import { authOptions } from "@/lib/auth";
import { NextResponse } from "next/server";
import { randomUUID } from "node:crypto";

const MAX_UPLOAD_SIZE = 10 * 1024 * 1024;
const IMAGE_EXTENSIONS: Record<string, string> = {
  "image/avif": "avif",
  "image/gif": "gif",
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
};

export async function POST(request: Request) {
  try {
    const session = await getServerSession(authOptions);
    if (session?.user.role !== "ADMIN") {
      return NextResponse.json({ error: "Unauthorized: No session found" }, { status: 401 });
    }

    let body: unknown;
    try {
      body = await request.json();
    } catch {
      return NextResponse.json({ error: "Invalid JSON request body" }, { status: 400 });
    }
    if (
      typeof body !== "object" ||
      body === null ||
      !("contentType" in body) ||
      !("size" in body) ||
      typeof body.contentType !== "string" ||
      typeof body.size !== "number"
    ) {
      return NextResponse.json({ error: "Invalid upload request" }, { status: 400 });
    }

    const extension = IMAGE_EXTENSIONS[body.contentType];
    if (!extension) {
      return NextResponse.json({ error: "Unsupported image type" }, { status: 415 });
    }
    if (!Number.isInteger(body.size) || body.size < 1 || body.size > MAX_UPLOAD_SIZE) {
      return NextResponse.json({ error: "Image must be smaller than 10 MB" }, { status: 400 });
    }

    const bucketName = process.env.R2_BUCKET_NAME;
    const publicUrl = process.env.R2_PUBLIC_URL?.replace(/\/+$/, "");
    if (!bucketName || !publicUrl) {
      throw new Error("R2_BUCKET_NAME and R2_PUBLIC_URL must be configured");
    }

    const key = `uploads/${randomUUID()}.${extension}`;
    const command = new PutObjectCommand({
      Bucket: bucketName,
      Key: key,
      ContentType: body.contentType,
      ContentLength: body.size,
    });
    const uploadUrl = await getSignedUrl(createR2Client(), command, { expiresIn: 300 });

    return NextResponse.json({
      uploadUrl,
      key,
      publicUrl: `${publicUrl}/${key}`,
    });
  } catch (error) {
    console.error("Media upload URL creation failed:", error);
    return NextResponse.json({ error: "Unable to prepare image upload" }, { status: 500 });
  }
}
