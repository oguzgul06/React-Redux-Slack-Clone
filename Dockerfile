# ---- Build aşaması ----
FROM --platform=$BUILDPLATFORM node:20-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

# Firebase ayarlarını REACT_APP_* env değişkenlerinden okuyorsan
# aşağıdaki satırları aç ve her değişken için bir ARG/ENV çifti ekle.
# (src/firebase.js içinde config sabit yazılıysa gerek yok.)
# ARG REACT_APP_FIREBASE_API_KEY
# ENV REACT_APP_FIREBASE_API_KEY=$REACT_APP_FIREBASE_API_KEY

# Eski react-scripts (v4 ve öncesi) + Node 17+ "openssl" hatası verirse aç:
# ENV NODE_OPTIONS=--openssl-legacy-provider

RUN npm run build

# ---- Çalıştırma aşaması ----
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]