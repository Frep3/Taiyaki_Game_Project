#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>
#include <assert.h>

#define ENEMY_WIDTH 8
#define ENEMY_HEIGHT 8

#define ENEMY_LEFT -1
#define ENEMY_RIGHT 1

#define ENEMY_IDLE 0
#define ENEMY_PATROL 1

typedef struct {
  uint16_t x;
  uint16_t y;
  int8_t direction;
  uint8_t state;
} Enemy;

// Mock room geometry
typedef struct {
  uint16_t width;
  uint16_t height;
  uint16_t floor_start;
  uint16_t floor_end;
  uint16_t floor_y;
  int32_t wall_x;
} Room;

// I've learn this in OBI, it paid off

bool valid(int x, int y, int limit_x, int limit_y) {
  if (x < 0 || x >= limit_x || y < 0 || y >= limit_y) return true;

  return false;
}

static bool room_is_solid(
  const Room *room,
  int32_t x,
  int32_t y
) {
  // Room boundaries
  if(valid(x, y, room->width, room->height))
    return true;

  // Floor geometry
  if (x >= room->floor_start &&
    x < room->floor_end &&
    y <= room-> floor_y)
    return true;

  // Mock obstacle
  if (x == room->wall_x &&
    y == room-> floor_y + 4)
    return true;

  return false;

}

static void enemy_update(
  const Room *room,
  Enemy *enemy
) {
  if (enemy->state != ENEMY_PATROL) return;

  int32_t candidate = (int32_t)enemy->x + enemy->direction;

  int32_t front = candidate;

  if (enemy->direction == ENEMY_RIGHT) front += ENEMY_WIDTH - 1;

  int32_t bottom = (int32_t)enemy->y - ENEMY_HEIGHT + 1;

  // Check room boundaries
  if (candidate < 0 ||
    candidate + ENEMY_WIDTH > room->width ||
    bottom <= 0 ||
    enemy->y >= room->height)
    goto turn;

  // Check the leading vertical edge
  for (int32_t y = bottom; y <= enemy->y; y++) {
    if (room_is_solid(room, front, y))
      goto turn;
  }

  // Check floor ahead
  if (!room_is_solid(room, front, bottom - 1))
    goto turn;

  // Commit movement
  enemy->x = (uint16_t)candidate;
  return;

turn:
  enemy->direction = -enemy->direction;
}

static void test_patrol(void) {
  const Room room = {320, 280, 0, 320, 9, -1};

  Enemy enemy = {20, 17, ENEMY_RIGHT, ENEMY_PATROL};

  enemy_update(&room, &enemy);
  assert(enemy.x == 21);

  enemy.direction = ENEMY_LEFT;

  enemy_update(&room, &enemy);
  assert(enemy.x == 20);

  puts("[PASS] Enemy patrol");
}

static void test_wall(void) {
  const Room room = {320, 280, 0, 320, 9, 40};

  Enemy enemy = {32, 17, ENEMY_RIGHT, ENEMY_PATROL};

  enemy_update(&room, &enemy);

  assert(enemy.x == 32);
  assert(enemy.direction == ENEMY_LEFT);

  enemy_update(&room, &enemy);
  assert(enemy.x == 31);

  puts("[PASS] Enemy wall collision");
}

static void test_ledge(void) {
  const Room room = {320, 280, 16, 40, 9, -1};

  Enemy enemy = {32, 17, ENEMY_RIGHT, ENEMY_PATROL};

  enemy_update(&room, &enemy);

  assert(enemy.x == 32);
  assert(enemy.direction == ENEMY_LEFT);

  enemy.x = 16;

  enemy_update(&room, &enemy);

  assert(enemy.x == 16);
  assert(enemy.direction == ENEMY_RIGHT);

  puts("[PASS] Enemy ledge detection");
}

int main(void) {
  test_patrol();
  test_wall();
  test_ledge();

  return 0;
}
