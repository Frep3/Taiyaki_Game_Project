# World Coordinates

- World X and Y use unsigned 16-bit values.
- X increases rightward and Y increases upward
- Room bitmaps are stored top-down
- Screen resolution is 160x192
- Target tile size is 4x10, with configurable height.
- The player hitbox remains independent of title size

## Geometry

```python
room_width_px = columns * 4
room_height_px = rows * tile_height

bitmap_y = room_height_px - 1 - world_y

tile _x = world / 4
tile_y = bitmap_y / tile_height

offset = tile_y * stride + tile_x / 8
mask $80 >> (tile_x & 7)
```

## Rules

- Out-of-bounds coordinates are solid.
- Bitmap offsets use 16-bit arithmetic.
- Guard rows are not playable geometry.
- Collision queries return solid/empty through Carry.
- Camera coordinates are independent of player state.
- RAM allocations must be checked before integration.
- Gameplay runs outside the visible kernel.

Current main uses 4x8 tiles. The target is 4x10.
