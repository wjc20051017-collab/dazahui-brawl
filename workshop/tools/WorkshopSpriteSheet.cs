using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;

public static class WorkshopSpriteSheet
{
    private const int CellWidth = 32;
    private const int CellHeight = 40;
    private const int FootLine = 36;

    public static string[] Measure(string path)
    {
        using (var source = new Bitmap(path))
        {
            var ranges = new List<Rectangle>();
            int first = -1;
            int last = -1;
            for (int x = 0; x < source.Width; x++)
            {
                int occupied = 0;
                for (int y = 0; y < source.Height; y++)
                    if (source.GetPixel(x, y).A >= 148) occupied++;
                if (occupied <= 4) continue;
                if (first >= 0 && x - last > 12)
                {
                    ranges.Add(Bounds(source, first, last + 1));
                    first = -1;
                }
                if (first < 0) first = x;
                last = x;
            }
            if (first >= 0) ranges.Add(Bounds(source, first, last + 1));
            var result = new List<string>();
            foreach (var box in ranges)
                result.Add(String.Format("x={0} y={1} width={2} height={3}", box.X, box.Y, box.Width, box.Height));
            return result.ToArray();
        }
    }

    public static void Save(string sourcePath, string savePath, int[] cuts, int[] viewMap, int maxHeight, int maxWidth)
    {
        using (var source = new Bitmap(sourcePath))
        using (var sheet = new Bitmap(CellWidth * 9, CellHeight * 8, PixelFormat.Format32bppArgb))
        using (var atlas = Graphics.FromImage(sheet))
        {
            for (int row = 0; row < 8; row++)
            {
                int view = viewMap[row];
                int viewIndex = Math.Abs(view) - 1;
                var bounds = Bounds(source, cuts[2 * viewIndex], cuts[2 * viewIndex + 1]);
                using (var pose = Resample(source, bounds, view < 0, maxHeight, maxWidth))
                {
                    for (int column = 0; column < 9; column++)
                    using (var frame = Animate(pose, row, column))
                        atlas.DrawImageUnscaled(frame, column * CellWidth, row * CellHeight);
                }
            }
            sheet.Save(savePath, ImageFormat.Png);
        }
    }

    private static Rectangle Bounds(Bitmap image, int start, int end)
    {
        int left = end, right = start, top = image.Height, bottom = 0;
        for (int x = start; x < end; x++)
        for (int y = 0; y < image.Height; y++)
        {
            if (image.GetPixel(x, y).A < 148) continue;
            left = Math.Min(left, x);
            right = Math.Max(right, x);
            top = Math.Min(top, y);
            bottom = Math.Max(bottom, y);
        }
        if (right <= left || bottom <= top) throw new ArgumentException("Sprite bounds are empty.");
        return Rectangle.FromLTRB(left, top, right + 1, bottom + 1);
    }

    private static Bitmap Resample(Bitmap source, Rectangle bounds, bool flip, int maxHeight, int maxWidth)
    {
        var sprite = new Bitmap(CellWidth, CellHeight, PixelFormat.Format32bppArgb);
        double scale = Math.Min((double)maxWidth / bounds.Width, (double)maxHeight / bounds.Height);
        int width = Math.Min(maxWidth, (int)Math.Round(bounds.Width * scale * 1.10));
        int height = (int)Math.Round(bounds.Height * scale);
        int left = (CellWidth - width) / 2;
        int top = FootLine - height + 1;
        for (int y = 0; y < height; y++)
        for (int x = 0; x < width; x++)
        {
            int sampleX = flip ? width - x - 1 : x;
            int px = bounds.X + Math.Min(bounds.Width - 1, (int)((sampleX + 0.5) * bounds.Width / width));
            int py = bounds.Y + Math.Min(bounds.Height - 1, (int)((y + 0.5) * bounds.Height / height));
            var color = source.GetPixel(px, py);
            if (color.A >= 148) sprite.SetPixel(left + x, top + y, Color.FromArgb(255, color.R, color.G, color.B));
        }
        return sprite;
    }

    private static Bitmap Animate(Bitmap pose, int direction, int column)
    {
        var frame = new Bitmap(CellWidth, CellHeight, PixelFormat.Format32bppArgb);
        var angle = direction * Math.PI / 4.0;
        int horizontal = (int)Math.Round(Math.Cos(angle));
        int vertical = (int)Math.Round(Math.Sin(angle));
        int bodyY = column == 1 || column == 3 || column == 5 ? -1 : 0;
        int bodyX = column == 7 ? horizontal : 0;
        if (column == 7) bodyY = vertical;
        for (int y = 0; y < CellHeight; y++)
        for (int x = 0; x < CellWidth; x++)
        {
            var pixel = pose.GetPixel(x, y);
            if (pixel.A == 0) continue;
            int shiftX = bodyX;
            int shiftY = bodyY;
            if (y >= FootLine - 3 && column >= 2 && column <= 5)
            {
                bool firstBoot = x < CellWidth / 2;
                bool firstStep = column < 4;
                shiftX = firstBoot == firstStep ? horizontal : -horizontal;
                shiftY = firstBoot == firstStep ? -1 : 0;
            }
            if (column == 8)
                pixel = Color.FromArgb(255, (pixel.R + 255) / 2, (pixel.G + 228) / 2, (pixel.B + 214) / 2);
            Set(frame, x + shiftX, y + shiftY, pixel);
        }
        return frame;
    }

    private static void Set(Bitmap image, int x, int y, Color color)
    {
        if (x >= 0 && x < image.Width && y >= 0 && y < image.Height) image.SetPixel(x, y, color);
    }
}
