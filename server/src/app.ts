import express, { type Express, type Request, type Response } from "express";

const app: Express = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get("/health", (_: Request, res: Response) => {
  console.log("inside the health endpoint");
  res.json({
    status: true,
    message: "healthy",
    uptime: process.uptime(),
  });
});

app.get("/:id", (req: Request, res: Response) => {
  const { id } = req.params as { id: string };

  console.log(id);

  return res.json({
    message: `${id}`,
    success: true,
    uptime: process.uptime(),
  });
});

export default app;
