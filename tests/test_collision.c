#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>
#include <assert.h>

#define PLAYER_WIDTH 8
#define PLAYER_HEIGHT 8

typedef struct {
  uint16_t columns;
  uint16_t rows;
  uint8_t stride;
  uint8_t tile_height;
  const uint8_t *bitmap;
} Room;

typedef struct {
  size_t offset;
  uint8_t mask;
} TileAddress;

typedef struct {
  int32_t x;
  int32_t y;
} Player;

static bool room_lookup(
  const Room *room,
  uint16_t x,
  uint16_t y,
  TileAddress *address
) {
  uint32_t width = room->columns *4u;
  uint32_t height = room-> rows * room->tile_height;

  if (x >= width || y >= height) return false;

  uint32_t bitmap_y = height - 1 - y;

  uint32_t tile_x = x / 4;
  uint32_t tile_y = bitmap_y / room->tile_height;

  address->offset = tile_y * room->stride + tile_x / 8;
  address->mask = 0x80u >> (tile_x & 7);

  return true;
}

static void expect_address(
  const Room *room,
  uint16_t x,
  uint16_t y,
  size_t offset,
  uint8_t mask
) {
  TileAddress address;

  assert(room_lookup(room, x, y, &address));
  assert(address.offset == offset);
  assert(address.mask == mask);
}

static void test_geometry(void) {
  const Room room8 = {40, 28, 5, 8, NULL};
  const Room room10 = {80, 28, 10, 10, NULL};
  const Room room12 = {40, 28, 5, 12, NULL};

  TileAddress address;

  // First and last rows
  expect_address(&room10, 0, 279, 0, 0x80);
  expect_address(&room10, 319, 0, 279, 0x01);

  // Horizontal byte boundaries
  expect_address(&room10, 31, 279, 0, 0x01);
  expect_address(&room10, 32, 279, 1, 0x80);

  // Vertical tile boundaries
  expect_address(&room10, 319, 9, 279, 0x01);
  expect_address(&room10, 319, 19, 269, 0x01);

  // 16-bit coordinate boundaries
  expect_address(&room10, 255, 255, 27, 0x01);
  expect_address(&room10, 256, 256, 28, 0x80);

  // Configurable tile heights
  expect_address(&room8, 0, 7, 135, 0x80);
  expect_address(&room8, 0, 8, 130, 0x80);

  expect_address(&room12, 0, 11, 135, 0x80);
  expect_address(&room12, 0, 12, 130, 0x80);

  // Out-of-bounds coordinates
  assert(!room_lookup(&room10, 320, 0, &address));
  assert(!room_lookup(&room10, 0, 280, &address));
  assert(!room_lookup(&room10, 65535, 0, &address));
  assert(!room_lookup(&room10, 0, 65535, &address));

  puts("[PASS] Room geometry");
}

static bool room_is_solid(
  const Room *room,
  uint16_t x,
  uint16_t y
) {
  TileAddress address;

  if (!room_lookup(room, x, y, &address)) return true;

  return (room->bitmap[address.offset] &
          address.mask) != 0;
}

static void test_solidity(void) {
  uint8_t bitmap[290] = {0};

  const Room room = {80, 28, 10, 10, bitmap};

  // MSB-first bit ordering
  bitmap[0] = 0x81;
  bitmap[1] = 0x80;

  assert(room_is_solid(&room, 0, 279));
  assert(room_is_solid(&room, 3, 279));
  assert(!room_is_solid(&room, 4, 279));
  assert(room_is_solid(&room, 31, 279));
  assert(room_is_solid(&room, 32, 279));
  assert(!room_is_solid(&room, 36, 279));

  // 16-bit coordinates
  bitmap[27] = 0x01;
  bitmap[28] = 0x80;

  assert(room_is_solid(&room, 255, 255));
  assert(room_is_solid(&room, 256, 256));

  // Bitmap offset above 255
  bitmap[279] = 0x01;

  assert(room_is_solid(&room, 319, 0));
  assert(room_is_solid(&room, 319, 9));
  assert(!room_is_solid(&room, 319, 10));

  // Protection row
  bitmap[280] = 0xFF;

  assert(!room_is_solid(&room, 0, 0));

  // Room boundaries
  assert(room_is_solid(&room, 320, 0));
  assert(room_is_solid(&room, 0, 280));
  assert(room_is_solid(&room, 65535, 0));
  assert(room_is_solid(&room, 0, 65535));

  puts("[PASS] Room solidity");
}

static void test_tile_heights(void) {
  uint8_t bitmap8[140] = {0};
  uint8_t bitmap12[140] = {0};

  const Room room8 = {40, 28, 5, 8, bitmap8};
  const Room room12 = {40, 28, 5, 12, bitmap12};

  bitmap8[135] = 0x80;
  bitmap12[135] = 0x80;

  // 4x8 tiles
  assert(room_is_solid(&room8, 0, 0));
  assert(room_is_solid(&room8, 0, 7));
  assert(!room_is_solid(&room8, 0, 8));

  // 4x12 tiles
  assert(room_is_solid(&room12, 0, 0));
  assert(room_is_solid(&room12, 0, 11));
  assert(!room_is_solid(&room12, 0, 12));

  puts("[PASS] Configurable tile heights");
}

static bool player_hitbox_clear(
  const Room *room,
  int32_t x,
  int32_t y
) {
  int32_t width = room->columns * 4;
  int32_t height = room->rows * room->tile_height;

  if (x < 0 || x > width - PLAYER_WIDTH) return false;
  if (y < PLAYER_HEIGHT - 1 || y >= height) return false;

  for (int32_t dy = 0; dy < PLAYER_HEIGHT; dy++) {
    for (int32_t dx = 0; dx < PLAYER_WIDTH; dx++) {
      if (room_is_solid(room, x + dx, y - dy)) return false;
    }
  }

  return true;
}

static void test_hitbox(void) {
  uint8_t bitmap[280] = {0};

  const Room room = {80, 28, 10, 10, bitmap};

  for (size_t i = 0; i < 10; i++) {
    bitmap[i] = 0xFF;       // Celling
    bitmap[270 + i] = 0xFF; // Floor
  }

  for (size_t row = 0; row < 28; row++) {
    bitmap[row * 10] |= 0x80;     // Left wall
    bitmap[row * 10 + 1] |= 0x80; // Inner wall
  }

  // Empty space
  assert(player_hitbox_clear(&room, 16, 100));

  // Left wall
  assert(player_hitbox_clear(&room, 4, 100));
  assert(!player_hitbox_clear(&room, 3, 100));

  // Inner wall
  assert(player_hitbox_clear(&room, 24, 100));
  assert(!player_hitbox_clear(&room, 25, 100));

  // Floor
  assert(player_hitbox_clear(&room, 16, 17));
  assert(!player_hitbox_clear(&room, 16, 16));

  // Ceiling
  assert(player_hitbox_clear(&room, 16, 269));
  assert(!player_hitbox_clear(&room, 16, 270));

  // 16-bit positions
  assert(player_hitbox_clear(&room, 255, 255));
  assert(player_hitbox_clear(&room, 256, 256));

  // Room boundaries
  assert(!player_hitbox_clear(&room, -1, 100));
  assert(!player_hitbox_clear(&room, 313, 100));
  assert(!player_hitbox_clear(&room, 16, 280));

  puts("[PASS] Player hitbox");

}

static bool collision_move_x(
  const Room *room,
  Player *player,
  int32_t target
) {
  while(player->x != target) {
    int32_t step = target > player->x ? 1 : -1;
    int32_t candidate = player->x + step;

    if (!player_hitbox_clear(
      room, candidate, player->y
    )) return false;

    player->x = candidate;
  }

  return true;
}

static bool collision_move_y(
  const Room *room,
  Player *player,
  int32_t target
) {
  while (player->y != target) {
    int32_t step = target > player->y ? 1 : -1;
    int32_t candidate = player->y + step;

    if (!player_hitbox_clear(
      room, player->x, candidate
    )) return false;

    player->y = candidate;
  }

  return true;
}

static void test_movement(void) {
  uint8_t bitmap[280] = {0};

  const Room room = {80, 28, 10, 10, bitmap};

  for (size_t i = 0; i < 10; i++) {
    bitmap[i] = 0xFF;
    bitmap[270 + 1] = 0xFF;
  }

  for (size_t row = 0; row < 28; row++) {
    bitmap[row * 10] |= 0x80;
    bitmap[row * 10 + 1] |= 0x80;
  }

  Player player = {16, 100};

  // Horizontal movement
  assert(collision_move_x(&room, &player, 20));
  assert(player.x == 20);

  // Right wall
  assert(!collision_move_x(&room, &player, 50));
  assert(player.x == 24);

  // Left wall
  assert(!collision_move_x(&room, &player, 0));
  assert(player.x == 4);

  // Inner wall from the opposite side
  player = (Player){40, 100};

  assert(!collision_move_x(&room, &player, 10));
  assert(player.x == 36);

  // Vertical movement
  assert(collision_move_y(&room, &player, 120));
  assert(player.y == 120);

  // Floor collision
  assert(!collision_move_y(&room, &player, 0));
  assert(player.y == 17);

  // Ceiling collision
  assert(!collision_move_y(&room, &player, 279));
  assert(player.y == 269);

  // Horizontal 16-bit boundary
  player = (Player){250, 250};

  assert(collision_move_x(&room, &player, 260));
  assert(player.x == 260);

  assert(collision_move_x(&room, &player, 250));
  assert(player.x == 250);

  // Vertical 16-bit boundary
  assert(collision_move_y(&room, &player, 260));
  assert(player.y == 260);

  assert(collision_move_y(&room, &player, 250));
  assert(player.y == 250);

  puts("[PASS] Player movement");
}

static void test_platform_collision(void) {
  uint8_t bitmap[280] = {0};

  const Room room = {80, 28, 10, 10, bitmap};

  // Platform at X=16..19 and Y=100..109
  bitmap[170] = 0x08;

  // Jumping into the underside of a platform
  Player player = {16, 90};

  assert(!collision_move_y(&room, &player, 130));
  assert(player.y == 99);

  // Falling onto the top of a platform
  player = (Player){16, 130};

  assert(!collision_move_y(&room, &player, 90));
  assert(player.y == 117);

  // Moving beside a platform
  player = (Player){24, 90};

  assert(collision_move_y(&room, &player, 130));
  assert(player.y == 130);

  // Interior hitbox collision
  // Both horizontal endpoints are outside the solid tile
  assert(!player_hitbox_clear(&room, 13, 107));

  puts("[PASS] Platform collision");
}

int main(void) {
  test_geometry();
  test_solidity();
  test_tile_heights();
  test_hitbox();
  test_movement();
  test_platform_collision();

  return 0;
}
