import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  app.enableCors({
    origin: true, // หรือระบุ ['http://10.0.2.2:3000','http://localhost:3000']
    credentials: true,
    methods: ['GET','HEAD','PUT','PATCH','POST','DELETE','OPTIONS'],
    allowedHeaders: ['Content-Type','Authorization'],
  });

  await app.listen(3001, '0.0.0.0');  // สำคัญสำหรับ emu
  console.log('API on http://0.0.0.0:3001');
}
bootstrap();
