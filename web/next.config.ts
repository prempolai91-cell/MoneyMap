import type { NextConfig } from "next";

const rawBackendUrl =
  process.env.BACKEND_INTERNAL_URL?.trim().replace(/\/$/, "") ?? "http://127.0.0.1:8000";
const backendInternalUrl = /^https?:\/\//i.test(rawBackendUrl)
  ? rawBackendUrl
  : `http://${rawBackendUrl}`;

const nextConfig: NextConfig = {
  reactStrictMode: true,
  async rewrites() {
    return [
      {
        source: "/api/v1/:path*",
        destination: `${backendInternalUrl}/api/v1/:path*`,
      },
    ];
  },
};

export default nextConfig;
