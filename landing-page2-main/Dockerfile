# Step 1: Use official NGINX image
FROM nginx:alpine

# Step 2: Set working directory
WORKDIR /usr/share/nginx/html

# Step 3: Remove default NGINX static files
RUN rm -rf ./*

# Step 4: Copy Angular build output to NGINX directory
COPY dist/todo/browser .

# Step 5: Add custom NGINX config to handle Angular routing
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Step 6: Expose port 80
EXPOSE 80

# Step 7: Start NGINX
CMD ["nginx", "-g", "daemon off;"]
