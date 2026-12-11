import type { NextConfig } from "next";

// GitHub Pages 静态发布时通过环境变量启用（scripts/publish-pages.sh 会设置），
// 平时本地开发、控制台预览都不受影响。
const isStatic = process.env.STATIC_EXPORT === "1";
// 注意：环境变量里不带前导斜杠（Windows 的 Git Bash 会把 "/xxx" 转成磁盘路径），
// 这里补上；留空表示发布到站点根目录。
const basePath = process.env.PAGES_BASE_PATH ? `/${process.env.PAGES_BASE_PATH}` : "";

const nextConfig: NextConfig = {
  ...(isStatic
    ? {
        // 静态导出：没有 Node 服务端，构建时需排除 app/api（由发布脚本处理）
        output: "export" as const,
        trailingSlash: true,
        basePath,
        assetPrefix: basePath || undefined,
      }
    : {}),

  // 下面这些可以保留
  images: {
    unoptimized: true,
  },
  typescript: {
    ignoreBuildErrors: true, // 忽略 TS 错误，方便快速部署
  },
};

export default nextConfig;
