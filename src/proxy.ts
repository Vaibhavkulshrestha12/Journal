import { withAuth } from "next-auth/middleware";

export const proxy = withAuth({
  callbacks: {
    authorized({ token }) {
      return token?.role === "ADMIN";
    },
  },
});

export const config = {
  matcher: ["/dashboard/:path*", "/api/upload/:path*"],
};
