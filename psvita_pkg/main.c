// RAGNAAR — Native 60fps PS Vita C Game Engine (320x180 -> 960x544 3x Integer Pixel Scaler)
#include <psp2/kernel/processmgr.h>
#include <psp2/kernel/sysmem.h>
#include <psp2/display.h>
#include <psp2/ctrl.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include "assets_vita.h"

#define CW 320
#define CH 180
#define VITA_W 960
#define VITA_H 544
#define GROUND_Y 150
#define WORLD_W 1600

static uint32_t canvas[CW * CH];

static inline void px(int x, int y, uint32_t c) {
    if ((unsigned)x < CW && (unsigned)y < CH) canvas[y * CW + x] = c;
}

static void fill_rect(int x0, int y0, int w, int h, uint32_t c) {
    for (int y = y0; y < y0 + h; y++)
        for (int x = x0; x < x0 + w; x++) px(x, y, c);
}

static void blit_frame(const uint32_t *src, int sw, int sh, int fi, int fw, int fh, int dx, int dy, int flip) {
    for (int y = 0; y < fh; y++) {
        for (int x = 0; x < fw; x++) {
            int sx = fi * fw + (flip ? (fw - 1 - x) : x);
            if (sx < 0 || sx >= sw || y < 0 || y >= sh) continue;
            uint32_t c = src[y * sw + sx];
            if ((c >> 24) > 128) px(dx + x, dy + y, c | 0xFF000000);
        }
    }
}

typedef struct { int x, y, hp, max_hp, boss, dead, atk_t, hurt_t; } Enemy;

int main(int argc, char *argv[]) {
    (void)argc; (void)argv;
    sceCtrlSetSamplingMode(SCE_CTRL_MODE_ANALOG);

    SceUID fb_uid = sceKernelAllocMemBlock("fb", SCE_KERNEL_MEMBLOCK_TYPE_USER_CDRAM_RW, 2 * 1024 * 1024, NULL);
    void *fb_base = NULL;
    sceKernelGetMemBlockBase(fb_uid, &fb_base);
    memset(fb_base, 0, VITA_W * VITA_H * 4);

    SceDisplayFrameBuf fb;
    memset(&fb, 0, sizeof(fb));
    fb.size = sizeof(fb);
    fb.base = fb_base;
    fb.pitch = VITA_W;
    fb.pixelformat = SCE_DISPLAY_PIXELFORMAT_A8B8G8R8;
    fb.width = VITA_W;
    fb.height = VITA_H;

    int world = 0, title = 1, px_pos = 80, py = GROUND_Y, vy = 0, facing = 1, hp = 120, gold = 0;
    int atk_t = 0, slam_t = 0, combo = 0, shake = 0, tick = 0;
    Enemy enemies[3] = {
        {260, GROUND_Y, 60, 60, 0, 0, 0, 0},
        {540, GROUND_Y, 70, 70, 0, 0, 0, 0},
        {1180, GROUND_Y, 220, 220, 1, 0, 0, 0}
    };

    SceCtrlData pad, prev_pad;
    memset(&prev_pad, 0, sizeof(prev_pad));

    while (1) {
        sceCtrlPeekBufferPositive(0, &pad, 1);
        uint32_t pressed = pad.buttons & ~prev_pad.buttons;
        tick++;

        if (title) {
            fill_rect(0, 0, CW, 45, 0xFF282018);
            fill_rect(0, 45, CW, 45, 0xFF3A2E24);
            fill_rect(0, 90, CW, 45, 0xFF504032);
            fill_rect(0, 135, CW, 45, 0xFF221C18);
            blit_frame(spr_ragnaar_idle, SPR_RAGNAAR_IDLE_W, SPR_RAGNAAR_IDLE_H, (tick / 8) % 6, 64, 64, 128, 70, 0);
            fill_rect(90, 148, 140, 14, 0xFF52A8DA); // Gold Start Bar
            if (pressed & SCE_CTRL_CROSS) title = 0;
        } else {
            int move = 0;
            if ((pad.buttons & SCE_CTRL_LEFT) || pad.lx < 85) move = -2;
            if ((pad.buttons & SCE_CTRL_RIGHT) || pad.lx > 170) move = 2;
            if (move != 0) { px_pos += move; facing = (move > 0) ? 1 : -1; }
            if (px_pos < 24) px_pos = 24;
            if (px_pos > WORLD_W - 24) px_pos = WORLD_W - 24;

            // Stairs at x=360..424
            int ground = GROUND_Y;
            if (px_pos >= 360 && px_pos <= 424) ground = GROUND_Y - ((px_pos - 360) * 48) / 64;
            if ((pressed & SCE_CTRL_CROSS) && py >= ground - 2) vy = -8;
            vy += 1;
            if (tick % 2 == 0) py += vy;
            if (py >= ground) { py = ground; vy = 0; }

            if (pressed & SCE_CTRL_SQUARE) { atk_t = 16; combo = (combo + 1) % 3; }
            if (pressed & SCE_CTRL_TRIANGLE) {
                if (px_pos > WORLD_W - 140) {
                    world = (world + 1) % 5;
                    px_pos = 80;
                    for (int i = 0; i < 3; i++) { enemies[i].dead = 0; enemies[i].hp = enemies[i].max_hp; }
                } else {
                    slam_t = 22; shake = 10;
                }
            }
            if (pressed & SCE_CTRL_CIRCLE) px_pos += facing * 28;

            // Combat hits
            if (atk_t > 0) atk_t--;
            if (slam_t > 0) slam_t--;
            if (shake > 0) shake--;
            for (int i = 0; i < 3; i++) {
                if (enemies[i].dead) continue;
                int dist = enemies[i].x - px_pos;
                if (dist < 0) dist = -dist;
                if (dist < 180 && dist > 26) enemies[i].x += (enemies[i].x > px_pos) ? -1 : 1;
                if ((atk_t == 10 || slam_t == 12) && dist < 48) {
                    enemies[i].hp -= (slam_t > 0) ? 35 : 16;
                    enemies[i].hurt_t = 8;
                    if (enemies[i].hp <= 0) { enemies[i].dead = 1; gold += enemies[i].boss ? 100 : 20; }
                }
                if (enemies[i].hurt_t > 0) enemies[i].hurt_t--;
            }

            int cam_x = px_pos - 130;
            if (cam_x < 0) cam_x = 0;
            if (cam_x > WORLD_W - CW) cam_x = WORLD_W - CW;
            int sx = (shake > 0) ? ((tick % 2) ? 2 : -2) : 0;

            // Sky bands per world
            uint32_t sky[4] = {0xFF332823, 0xFF40322B, 0xFF56453A, 0xFF7A6758};
            if (world == 1) { sky[0]=0xFF2C2216; sky[1]=0xFF443420; sky[2]=0xFF604C2E; sky[3]=0xFF8A744C; }
            if (world == 4) { sky[0]=0xFF181E26; sky[1]=0xFF203244; sky[2]=0xFF2A506E; sky[3]=0xFF3C7EA8; }
            for (int b = 0; b < 4; b++) fill_rect(0, b * 38, CW, 38, sky[b]);
            fill_rect(0, GROUND_Y - 2, CW, 4, 0xFFA3958A);
            fill_rect(0, GROUND_Y + 2, CW, CH - GROUND_Y, 0xFF443935);

            // Props: Stairs, Ladder, Longship, Door
            blit_frame(spr_stairs, SPR_STAIRS_W, SPR_STAIRS_H, 0, 64, 48, 360 - cam_x + sx, GROUND_Y - 48, 0);
            blit_frame(spr_ladder, SPR_LADDER_W, SPR_LADDER_H, 0, 24, 64, 700 - cam_x + sx, GROUND_Y - 64, 0);
            int ship_y = GROUND_Y - 56 + (int)(sinf(tick * 0.08f) * 3.0f);
            blit_frame(spr_longship, SPR_LONGSHIP_W, SPR_LONGSHIP_H, 0, 144, 72, 920 - cam_x + sx, ship_y, 0);
            blit_frame(spr_door, SPR_DOOR_W, SPR_DOOR_H, 0, 32, 56, WORLD_W - 100 - cam_x + sx, GROUND_Y - 56, 0);

            // Enemies & Boss
            for (int i = 0; i < 3; i++) {
                if (enemies[i].dead) continue;
                int ex = enemies[i].x - cam_x + sx;
                if (enemies[i].boss) {
                    blit_frame(spr_boss_atk, SPR_BOSS_ATK_W, SPR_BOSS_ATK_H, (tick / 10) % 3, 128, 128, ex - 64, enemies[i].y - 116, enemies[i].x < px_pos);
                } else {
                    blit_frame(spr_enemy_idle, SPR_ENEMY_IDLE_W, SPR_ENEMY_IDLE_H, (tick / 10) % 4, 64, 64, ex - 32, enemies[i].y - 58, enemies[i].x < px_pos);
                }
            }

            // Ragnaar
            int rx = px_pos - cam_x + sx - 32, ry = py - 58;
            if (slam_t > 0) {
                int f = 3 - (slam_t * 4) / 23;
                blit_frame(spr_ragnaar_slam, SPR_RAGNAAR_SLAM_W, SPR_RAGNAAR_SLAM_H, f, 64, 64, rx, ry, facing < 0);
                blit_frame(spr_vfx_slam, SPR_VFX_SLAM_W, SPR_VFX_SLAM_H, f, 64, 64, rx + facing * 24, ry, facing < 0);
            } else if (atk_t > 0) {
                int f = combo * 3 + (2 - (atk_t * 3) / 17);
                blit_frame(spr_ragnaar_combo, SPR_RAGNAAR_COMBO_W, SPR_RAGNAAR_COMBO_H, f, 64, 64, rx, ry, facing < 0);
            } else if (move != 0) {
                blit_frame(spr_ragnaar_walk, SPR_RAGNAAR_WALK_W, SPR_RAGNAAR_WALK_H, (tick / 5) % 8, 64, 64, rx, ry, facing < 0);
            } else {
                blit_frame(spr_ragnaar_idle, SPR_RAGNAAR_IDLE_W, SPR_RAGNAAR_IDLE_H, (tick / 8) % 6, 64, 64, rx, ry, facing < 0);
            }

            // Native HUD (HP + Gold + World)
            fill_rect(8, 8, 82, 7, 0xFF18161E);
            fill_rect(9, 9, (hp * 80) / 120, 5, 0xFF3A44B8);
            fill_rect(8, 17, 42, 4, 0xFF48A8DA);
        }

        // 3x Integer Blit 320x180 -> 960x540 centered in 960x544 PS Vita Framebuffer
        uint32_t *dst = (uint32_t *)fb_base + 2 * VITA_W;
        for (int y = 0; y < CH; y++) {
            uint32_t *row0 = dst + (y * 3) * VITA_W;
            uint32_t *row1 = row0 + VITA_W;
            uint32_t *row2 = row1 + VITA_W;
            for (int x = 0; x < CW; x++) {
                uint32_t c = canvas[y * CW + x];
                int dx = x * 3;
                row0[dx] = row0[dx+1] = row0[dx+2] = c;
                row1[dx] = row1[dx+1] = row1[dx+2] = c;
                row2[dx] = row2[dx+1] = row2[dx+2] = c;
            }
        }

        prev_pad = pad;
        sceDisplaySetFrameBuf(&fb, SCE_DISPLAY_SETBUF_NEXTFRAME);
        sceDisplayWaitVblankStart();
    }

    sceKernelFreeMemBlock(fb_uid);
    sceKernelExitProcess(0);
    return 0;
}
