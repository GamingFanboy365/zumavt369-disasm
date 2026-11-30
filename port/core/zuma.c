/*
 * Zuma (VT369) game logic, ported from src/bank3e.s.  See zuma.h.
 *
 * Each function is a translation of the routine with the same name and
 * keeps its quirks (8-bit wraparound, the carry-based checks, reads past
 * the ends of tables), because the port is checked against the original
 * frame by frame.  Variables are the original's RAM (ram.h).  Constant data
 * is read through rd() from the original's CPU address space.
 */
#include "zuma.h"
#include "ram.h"
#include "symbols.h"
#include "romdata.h"

uint8_t zuma_ram[0x1000];
uint8_t zuma_ntwin[0x1000];

typedef uint8_t u8;
typedef uint16_t u16;

/* ---- the original's CPU address space (reads only) ------------------------- */
static u8 path_bank;                    /* VT_PRG8000 as set by GetPathXY */

static u8 rd(u16 a)
{
    if (a < 0x1000)
        return zuma_ram[a];
    if (a >= 0xC000)
        return rom_fixed[a - 0xC000];
    if (a >= 0x6000 && a < 0x8000)      /* bank $3B (Reset sets VT_PRG6000 = $3B) */
        return rom_6000[a - 0x6000];
    if (a >= 0x8000) {                  /* $8000: path_bank, $A000: path_bank + 1 */
        unsigned bank = path_bank + ((a >> 13) & 1);
        return rom_path_banks[(bank - rom_path_bank_first) * 0x2000u + (a & 0x1FFF)];
    }
    return 0;
}

static u16 rd16(u16 a) { return rd(a) | rd((u16)(a + 1)) << 8; }

/* ---- sound (bank3b.s) --------------------------------------------------------- */
static void sound_play(int ch, u8 sample)
{
    /* SampleTable: 8 bytes per entry, byte 4 = loop flag */
    zuma_plat_play(ch, sample, rd((u16)(SYM_SampleTable + sample * 8 + 4)) & 1);
}

/* ---- small helpers ------------------------------------------------------------------ */
static void Random(void)
{
    u8 s = RandomSeed, a = s;
    a <<= 2;  a ^= s;
    a <<= 1;  a ^= s;
    a <<= 1;  a ^= s;
    a <<= 4;  a ^= s;
    u8 c = a >> 7;                      /* asl a: carry out */
    RandomSeed = (u8)(s << 1 | c);      /* rol RandomSeed */
}

static u8 AbsA(u8 a)                    /* after an SBC: negate if bit 7 */
{
    if (!(a & 0x80))
        return a;
    AbsTmp = a;
    return (u8)(0 - AbsTmp);
}

static void GetPathXY(void)
{
    u8 y = StageLayout * 2;
    path_bank = rd((u16)(SYM_PathBankTable + y));
    u16 p = (u16)(rd16((u16)(SYM_PathBaseTable + y)) + (PathPos[0] | PathPos[1] << 8));
    PathPtr[0] = (u8)p;
    PathPtr[1] = (u8)(p >> 8);
    PathY = rd(p);
    PathX = rd((u16)(p + 1));
}

/* Set chain ball x's sprite from its path position (repeated in many states). */
static void ball_sprite(u8 x, u8 tile)
{
    BallSprTile[x] = tile;
    BallSprAttr[x] = BallColor[x];
    BallSprX[x] = PathX - 7;
    BallSprY[x] = PathY - 8;
}

static void set_pathpos(u8 x)
{
    PathPos[0] = BallPosLo[x];
    PathPos[1] = BallPosHi[x];
}

static void add_pos(u8 x, int d)        /* 16-bit add to a ball's position */
{
    u16 p = (u16)((BallPosLo[x] | BallPosHi[x] << 8) + d);
    BallPosLo[x] = (u8)p;
    BallPosHi[x] = (u8)(p >> 8);
}

/* PathEnd < PathPos? (the 16-bit compare in State_Play_MoveChain / State_Lose) */
static int past_end(void)
{
    return (PathEnd[0] | PathEnd[1] << 8) < (PathPos[0] | PathPos[1] << 8);
}

/* ---- DrawMetasprite (planar OAM path; the 4-byte path is never used) ---------- */
static void DrawMetasprite(u8 x)
{
    MSpr_RowX[0] = MSpr_X[0];
    MSpr_RowX[1] = MSpr_X[1];
    for (;;) {
        if (x >= 0x80)
            return;
        u16 p = MSpr_Ptr[0] | MSpr_Ptr[1] << 8;
        u8 b1 = rd((u16)(p + 1));
        if (b1 == 0xFF) {               /* end: hide slots up to MSpr_EndSlot */
            while (x < MSpr_EndSlot) {
                OAM_Y[x] = 0xF0;
                x++;
            }
            return;
        }
        if (b1 == 0xFE) {               /* next row */
            p += 2;
            u16 yy = (u16)(MSpr_Y[0] + MSpr_DY);
            MSpr_Y[0] = (u8)yy;
            MSpr_Y[1] = (MSpr_Y[1] + (yy >> 8)) & 1;
            MSpr_X[0] = MSpr_RowX[0];
            MSpr_X[1] = MSpr_RowX[1];
        } else {
            if (b1 != 0xFD) {           /* a sprite cell */
                u8 b0 = rd(p);
                OAM_Tile[x] = (u8)(b0 << 1);
                u8 c = b0 >> 7;         /* carry of asl -> rol: tile bit 8 */
                Tmp0 = (u8)((((b1 & 3) << 1) | c) << 2);
                MSpr_Attr = (b1 & 0x30) >> 4;
                OAM_Attr[x] = (u8)(((MSpr_Y[1] << 1 | MSpr_X[1]) << 6) | Tmp0 | MSpr_Attr);
                OAM_Y[x] = MSpr_Y[0];
                OAM_X[x] = MSpr_X[0];
                x++;
            }
            p += 2;                     /* sprite cell or MS_SKIP: next column */
            u16 xx = (u16)(MSpr_X[0] + MSpr_DX);
            MSpr_X[0] = (u8)xx;
            MSpr_X[1] = (MSpr_X[1] + (xx >> 8)) & 1;
        }
        MSpr_Ptr[0] = (u8)p;
        MSpr_Ptr[1] = (u8)(p >> 8);
    }
}

static void set_mspr(u16 ptr)
{
    MSpr_Ptr[0] = (u8)ptr;
    MSpr_Ptr[1] = (u8)(ptr >> 8);
}

/* ---- per-frame routines (in NMI order) ----------------------------------------- */
static void DrawHUD(void)
{
    static const u16 score_at[4] = { 0x33B, 0x33A, 0x339, 0x338 };   /* Score[0..3] */
    u8 x = 0;
    Tmp0 = Level + 1;
    while (Tmp0 >= 10) {
        Tmp0 -= 10;
        x++;
    }
    zuma_ntwin[0x326] = rd((u16)(SYM_HUDDigitTop + x));
    zuma_ntwin[0x346] = rd((u16)(SYM_HUDDigitBottom + x));
    zuma_ntwin[0x327] = rd((u16)(SYM_HUDDigitTop + Tmp0));
    zuma_ntwin[0x347] = rd((u16)(SYM_HUDDigitBottom + Tmp0));
    for (int i = 3; i >= 0; i--) {
        zuma_ntwin[score_at[i]] = rd((u16)(SYM_HUDDigitTop + Score[i]));
        zuma_ntwin[score_at[i] + 0x20] = rd((u16)(SYM_HUDDigitBottom + Score[i]));
    }
}

static void PickNextColor(void)
{
    if (BallCount >= 6) {
        Random();
        NextColor = RandomSeed & 3;
        return;
    }
    for (;;) {
        Random();
        u8 a = RandomSeed & 3;
        Tmp0 = a;
        u8 x = 0;
        do {
            if (a == BallColor[x]) {
                NextColor = Tmp0;
                return;
            }
            x++;
        } while (x != BallCount);
    }
}

static void back_to_play(void)          /* State_Pop @too_short, State_Remove @too_short, State_CloseGap @back_to_play */
{
    GameState = GS_PLAY;
    ShotState = 2;
    PickNextColor();
}

static void State_CloseGap(void)
{
    if (GameState != GS_CLOSEGAP)
        return;
    u8 x = OldBallCount - 1;
    do {
        if (BallFlag[x] != 0xFF) {
            if (x >= BallCount) {
                BallSprTile[x] = 0;
                BallSprY[x] = 0xF0;
            } else {
                if (x < MatchStart)
                    add_pos(x, -2);
                set_pathpos(x);
                GetPathXY();
                ball_sprite(x, 2);
            }
        }
        x--;
    } while (x != 0xFF);

    Tmp4 = 0;
    if (MatchStart == 0) {
        back_to_play();
        return;
    }
    if (MatchStart == BallCount) {
        Tmp0 = Level + 0x20;
        if (BallsSpawned >= Tmp0) {
            back_to_play();
            return;
        }
        Tmp2 = 0x14;
        Tmp4 = 0x14;
        Tmp3 = 0;
    } else {
        u16 p = (u16)((BallPosLo[MatchStart] | BallPosHi[MatchStart] << 8) + 0x14);
        Tmp2 = (u8)p;
        Tmp3 = (u8)(p >> 8);
    }
    x = MatchStart - 1;
    Tmp0 = BallPosLo[x];
    Tmp1 = BallPosHi[x];
    if (Tmp3 != Tmp1 || Tmp2 != Tmp0)
        return;
    if (Tmp4)
        SpawnTimer = 0x0B;
    GameState = GS_FINDMATCH;
    BallIndex = MatchStart - 1;
}

static void AddScore(void)
{
    LeftoverA += 3;
    if (LeftoverA >= 8) {
        LeftoverA -= 8;
        LeftoverB++;
        if (LeftoverB >= 0x0B) {
            LeftoverA = 7;
            LeftoverB = 0x0A;
        }
    }
    Score[0] += Tmp0;
    while (Score[0] >= 10) {
        Score[0] -= 10;
        if (++Score[1] != 10) continue;
        Score[1] = 0;
        if (++Score[2] != 10) continue;
        Score[2] = 0;
        Score[3]++;
    }
}

static void State_Remove(void)
{
    if (GameState != GS_REMOVE)
        return;
    u8 n = MatchEnd - MatchStart;
    if (n < 3) {
        back_to_play();
        return;
    }
    Tmp0 = n;
    OldBallCount = BallCount;
    BallCount -= Tmp0;
    if (BallCount == 0) {
        MainRequest = 1;
        Level++;
        return;
    }
    AddScore();
    if (MatchEnd != OldBallCount) {
        u8 x = MatchEnd, y = MatchStart;
        do {
            BallPosLo[y] = BallPosLo[x];
            BallPosHi[y] = BallPosHi[x];
            BallColor[y] = BallColor[x];
            BallFlag[y] = BallFlag[x];
            x++;
            y++;
        } while (y != BallCount);
    }
    /* MatchEffect_Stub: RTS */
    GameState = GS_CLOSEGAP;
    sound_play(2, 6);
}

static void State_Pop(void)
{
    if (GameState != GS_POP1 && GameState != GS_POP2 && GameState != GS_POP3)
        return;
    /* "LDA BallCount / BCS": the carry from the CMP above is always set */
    if ((u8)(MatchEnd - MatchStart) < 3) {
        back_to_play();
        return;
    }
    Tmp0 = MatchStart - 1;
    u8 x = MatchEnd - 1;
    do {
        if (BallFlag[x] != 0xFF) {
            set_pathpos(x);
            GetPathXY();
            ball_sprite(x, (u8)((GameState - 1) * 2));
        }
        x--;
    } while (x != Tmp0);
    if (++AnimTimer == 4) {
        AnimTimer = 0;
        GameState++;
    }
}

static void State_FindMatch(void)
{
    if (GameState != GS_FINDMATCH)
        return;
    u8 x = BallIndex;
    Tmp0 = BallColor[x];
    for (;;) {
        x--;
        if (BallColor[x] != Tmp0)
            break;
        BallFlag[x] = 0xFE;
        if (x == 0xFF)
            break;
    }
    MatchStart = x + 1;
    x = BallIndex;
    do {
        if (BallColor[x] != Tmp0)
            break;
        BallFlag[x] = 0xFE;
        x++;
    } while (x != BallCount);
    MatchEnd = x;
    MatchColor = Tmp0;
    GameState = GS_POP1;
}

static void MoveShotToInsertPoint(void)
{
    set_pathpos(BallIndex);
    GetPathXY();
    u8 a = OAM_X[0] + 8;
    if (a != PathX) {
        if (a < PathX) OAM_X[0]++;
        else OAM_X[0]--;
    }
    a = OAM_Y[0] + 8;
    if (a != PathY) {
        if (a < PathY) OAM_Y[0]++;
        else OAM_Y[0]--;
    }
}

static void State_Insert(void)
{
    if (GameState != GS_INSERT)
        return;
    u8 x = BallCount - 1;
    do {
        if (BallFlag[x] != 0xFF) {
            if (x > BallIndex) {
                set_pathpos(x);
                GetPathXY();
                ball_sprite(x, 2);
            } else {
                add_pos(x, 2);
                set_pathpos(x);
                GetPathXY();
                ball_sprite(x, x < BallIndex ? 2 : 0);
            }
        }
        x--;
    } while (x != 0xFF);
    MoveShotToInsertPoint();
    AnimTimer++;
    if (AnimTimer == 0x0B) {
        BallColor[BallIndex] = OAM_Attr[0];
        BallFlag[BallIndex] = 0;
        OAM_Y[0] = 0xF0;
    } else if (AnimTimer == 0x0C) {
        AnimTimer = 0;
        GameState = GS_FINDMATCH;
    }
}

static void State_Play_MoveChain(void)
{
    if (GameState != GS_PLAY)
        return;
    if (++StepTimer != StepDelay)
        return;
    StepTimer = 0;
    SpawnTimer++;
    u8 x = BallCount - 1;
    do {
        if (BallFlag[x] != 0xFF) {
            add_pos(x, 2);
            set_pathpos(x);
            if (past_end()) {
                GameState = GS_LOSE;
                return;
            }
            GetPathXY();
            ball_sprite(x, 2);
        }
        x--;
    } while (x != 0xFF);
    if (SpawnTimer < 0x0B)
        return;
    Tmp0 = Level + 0x20;
    if (BallsSpawned >= Tmp0)
        return;
    BallsSpawned++;
    BallCount++;
    x = BallCount - 1;
    BallPosLo[x] = 0;
    BallPosHi[x] = 0;
    SpawnTimer = 0;
    Random();
    BallColor[x] = RandomSeed & 3;
    BallFlag[x] = 0;
    if (BallCount >= 0x10 && StepDelay < 8)
        StepDelay++;
}

static void State_Lose(void)
{
    if (GameState != GS_LOSE)
        return;
    if (!(zuma_plat_active() & 4))
        sound_play(2, 8);
    u8 x = BallCount - 1;
    do {
        add_pos(x, 4);
        set_pathpos(x);
        if (past_end()) {
            add_pos(x, -4);
            BallSprTile[x] = 0;
            BallSprAttr[x] = 0x80;
            if ((u8)(x + 1) == BallCount) {
                MainRequest = 2;
                return;
            }
        } else {
            GetPathXY();
            ball_sprite(x, 2);
        }
        x--;
    } while (x != 0xFF);
}

static u16 square(u8 v) { return (u16)(v * v); }   /* the VT369 ALU, 8-bit operands */

static void InsertShotBall(void)
{
    Tmp0 = 0;
    Tmp1 = 0;
    u8 x = BallIndex + 1;
    if (x != BallCount && BallColor[x] == OAM_Attr[0])
        Tmp0 = 1;
    x = BallIndex;
    if (x != 0 && BallColor[(u8)(x - 1)] == OAM_Attr[0])
        Tmp1 = 1;

    if (Tmp1 == Tmp0) {
        /* compare the distances to the path points 20 units ahead and behind
         * (only the low bytes of the squares are used, as in the original) */
        u16 pos = BallPosLo[BallIndex] | BallPosHi[BallIndex] << 8;
        u16 p = (u16)(pos + 0x14);
        PathPos[0] = (u8)p; PathPos[1] = (u8)(p >> 8);
        GetPathXY();
        Tmp0 = AbsA((u8)(OAM_X[0] + 8 - PathX));
        Tmp1 = AbsA((u8)(OAM_Y[0] + 8 - PathY));
        p = (u16)(pos - 0x14);
        PathPos[0] = (u8)p; PathPos[1] = (u8)(p >> 8);
        GetPathXY();
        Tmp2 = AbsA((u8)(OAM_X[0] + 8 - PathX));
        Tmp3 = AbsA((u8)(OAM_Y[0] + 8 - PathY));
        Tmp0 = (u8)square(Tmp0);
        Tmp0 = (u8)(square(Tmp1) + Tmp0);
        Tmp2 = (u8)square(Tmp2);
        u8 a = (u8)(square(Tmp3) + Tmp2);
        if (a >= Tmp0)
            BallIndex++;
    } else if (Tmp1 < Tmp0) {
        BallIndex++;
    }

    if (BallIndex == BallCount) {       /* append behind the last ball */
        BallCount++;
        x = BallCount - 2;
        u16 p = (u16)((BallPosLo[x] | BallPosHi[x] << 8) - 0x14);
        BallPosLo[(u8)(x + 1)] = (u8)p;
        BallPosHi[(u8)(x + 1)] = (u8)(p >> 8);
        BallColor[(u8)(x + 1)] = OAM_Attr[0];
        BallFlag[(u8)(x + 1)] = 0;
        OAM_Y[0] = 0xF0;
        GameState = GS_FINDMATCH;
        return;
    }
    BallCount++;
    x = BallCount - 2;
    while (x != 0xFF && x >= BallIndex) {
        BallPosLo[(u8)(x + 1)] = BallPosLo[x];
        BallPosHi[(u8)(x + 1)] = BallPosHi[x];
        BallColor[(u8)(x + 1)] = BallColor[x];
        BallFlag[(u8)(x + 1)] = BallFlag[x];
        x--;
    }
    GameState = GS_INSERT;
    sound_play(2, 5);
    BallFlag[BallIndex] = 0;
}

static void State_Play_CheckHit(void)
{
    if (GameState != GS_PLAY)
        return;
    if (StepTimer == 0)                 /* not on frames where the chain stepped */
        return;
    BallIndex = BallCount - 1;
    u8 x = BallIndex;
    for (;;) {
        Tmp0 = AbsA((u8)(BallSprX[x] - OAM_X[0]));
        Tmp1 = AbsA((u8)(BallSprY[x] - OAM_Y[0]));
        u16 d = square(Tmp0);
        Tmp2 = (u8)d;
        Tmp3 = (u8)(d >> 8);
        u16 sum = (u16)(square(Tmp1) + (Tmp2 | Tmp3 << 8));
        Tmp2 = (u8)sum;
        if ((sum >> 8) == 0 && Tmp2 < 0xA0) {
            InsertShotBall();
            return;
        }
        BallIndex--;
        x--;
        if (x == 0xFF)
            return;
    }
}

static void UpdateShooter(void)
{
    if (Joy1 & ZUMA_RIGHT) {
        if (ShooterX[1] != 0 || ShooterX[0] < 0xE0) {
            u16 v = (u16)(ShooterX[0] + 2);
            ShooterX[0] = (u8)v;
            ShooterX[1] = (ShooterX[1] + (v >> 8)) & 1;
        }
    }
    if (Joy1 & ZUMA_LEFT) {
        if (ShooterX[0] >= 4) {
            u16 v = (u16)(ShooterX[0] - 2);
            ShooterX[0] = (u8)v;
            ShooterX[1] = (ShooterX[1] - ((v >> 8) & 1)) & 1;
        }
    }
    if (StepDelay != 1) {
        if (ShotState == 0 && (Joy1 & 0xC0)) {
            ShotState = 1;
            sound_play(2, 4);
        }
        if (ShotState == 2 && !(Joy1 & 0xC0))
            ShotState = 0;
    }
    set_mspr(SYM_MSpr_Shooter);
    MSpr_Unused = 0;
    MSpr_DX = 0x10;
    MSpr_DY = 0x10;
    MSpr_Y[0] = 0xB0;
    MSpr_Y[1] = 0;
    MSpr_X[0] = ShooterX[0];
    MSpr_X[1] = ShooterX[1];
    DrawMetasprite(1);
    OAM_Attr[1] = NextColor;
    OAM_Attr[2] = NextColor;
    OAM_Attr[3] = NextColor;
}

static void UpdateShotBall(void)
{
    if (ShotState == 0 || ShotState == 2) {
        OAM_Tile[0] = 2;
        OAM_Attr[0] = NextColor;
        OAM_X[0] = ShooterX[0] + 0x10;
        OAM_Y[0] = 0xAB;
    } else if (ShotState == 1) {
        if (GameState != GS_PLAY)
            return;
        OAM_Y[0] -= 3;
        if (OAM_Y[0] >= 0xF0) {
            ShotState = 2;
            PickNextColor();
        }
    }
}

static void State_Intro(void)
{
    if (GameState != GS_INTRO)
        return;
    set_mspr(SYM_MSpr_LevelBanner);
    MSpr_X[0] = 0x58;
    MSpr_Y[0] = 0xAC;
    MSpr_X[1] = 0;
    MSpr_Y[1] = (FrameCounter & 0x10) >> 4;     /* blink: Y bit 8 */
    MSpr_EndSlot = MSpr_Y[1];
    MSpr_TileOfs = MSpr_Y[1];
    MSpr_Attr = StageLayout;
    MSpr_DX = 8;
    MSpr_DY = 0x10;
    DrawMetasprite(0);
    u8 x = 0;
    Tmp0 = Level + 1;
    while (Tmp0 >= 10) {
        Tmp0 -= 10;
        x++;
    }
    OAM_Tile[4] = (u8)(rd((u16)(SYM_IntroDigitTiles + x * 2)) << 1);
    OAM_Tile[5] = (u8)(rd((u16)(SYM_IntroDigitTiles + Tmp0 * 2)) << 1);
    if (++IntroTimer >= 0x80) {
        IntroTimer = 0;
        GameState = GS_PLAY;
        for (int i = 0; i < 8; i++)
            OAM_Y[i] = 0xF0;
        sound_play(2, 3);
    }
}

static void DrawPathHole(void)
{
    set_mspr(SYM_MSpr_Hole);
    MSpr_X[0] = rd((u16)(SYM_PathHoleX + StageLayout));
    MSpr_Y[0] = rd((u16)(SYM_PathHoleY + StageLayout));
    MSpr_X[1] = 0;
    MSpr_Y[1] = 0;
    MSpr_EndSlot = 0;
    MSpr_TileOfs = 0;
    MSpr_Attr = 0;
    MSpr_DX = 0x10;
    MSpr_DY = 0x10;
    DrawMetasprite(8);
}

/* ---- main loop pieces ------------------------------------------------------------- */
static void ClearRAM(void)
{
    for (int i = 0; i < 0x100; i++) {
        zuma_ram[i] = 0;
        for (int page = 4; page <= 0xE; page++)
            zuma_ram[page << 8 | i] = 0;
    }
}

static void ClearShadowOAM(void)
{
    for (int i = 0; i < 0x80; i++)
        OAM_Y[i] = OAM_Tile[i] = OAM_Attr[i] = OAM_X[i] = 0xF0;
}

static void StartLevel(void)
{
    ClearRAM();
    ClearShadowOAM();
    StageLayout = Level & 3;
    ScreenIndex = StageLayout;
    NametableSelect = 0;
    IRQSplitTotal = 0;
    /* SetVideoMode: copies VideoModeTable to the PPU shadows, loads the stage */
    u16 vm = (u16)(SYM_VideoModeTable + ScreenIndex * 4);
    Shadow_HIRES = rd(vm);
    Shadow_ENHANCED = rd((u16)(vm + 1));
    Shadow_SPRMODE = rd((u16)(vm + 2));
    Shadow_PPUMODE = rd((u16)(vm + 3));
    zuma_plat_load_stage(StageLayout);
    for (int i = 0; i < 0x100; i++)
        BallFlag[i] = 0xFF;
    StepDelay = 1;
    BallPosLo[0] = 0;
    BallPosHi[0] = 0;
    BallFlag[0] = 0;
    Random();
    BallColor[0] = RandomSeed & 3;
    BallCount = 1;
    PathEnd[0] = rd((u16)(SYM_PathEndTable + StageLayout * 2));
    PathEnd[1] = rd((u16)(SYM_PathEndTable + StageLayout * 2 + 1));
    ShooterX[0] = 0x70;
    LeftoverA = 7;
    LeftoverB = 0x0A;
    MainRequest = 0;
    GameState = GS_INTRO;
    sound_play(0, 1);
    sound_play(1, 2);
    Shadow_PPUMASK = 0x1E;
}

static void ColdStart(void)
{
    ClearRAM();
    for (int i = 0; i < 0x1000; i++)    /* ClearRAM3000AndOAM: the VRAM window */
        zuma_ntwin[i] = 0;
    if (RandomSeed == 0)
        RandomSeed = 0x5A;
    Level = 0;
    Score[0] = Score[1] = Score[2] = Score[3] = 0;
    StartLevel();
}

static int game_over_wait;              /* MainLoop_GameOver is waiting */

void zuma_power_on(void)
{
    for (int i = 0; i < 0x1000; i++)
        zuma_ram[i] = 0;
    /* Reset: LCD and sound setup are the platform's business */
    zuma_ram[0x100] = 0x4C;             /* SetNMIHandler / SetIRQHandler: JMP stubs */
    zuma_ram[0x101] = (u8)SYM_NMI;
    zuma_ram[0x102] = (u8)(SYM_NMI >> 8);
    zuma_ram[0x103] = 0x4C;
    zuma_ram[0x104] = (u8)SYM_IRQ;
    zuma_ram[0x105] = (u8)(SYM_IRQ >> 8);
    game_over_wait = 0;
    ColdStart();
}

void zuma_resume(const uint8_t ram[0x1000])
{
    for (int i = 0; i < 0x1000; i++)
        zuma_ram[i] = ram[i];
    game_over_wait = 0;
}

void zuma_frame(uint8_t buttons)
{
    /* NMI */
    FrameCounter++;
    DrawHUD();
    State_CloseGap();
    State_Remove();
    State_Pop();
    State_FindMatch();
    State_Insert();
    State_Play_MoveChain();
    State_Lose();
    State_Play_CheckHit();
    UpdateShooter();
    UpdateShotBall();
    State_Intro();
    DrawPathHole();
    /* DrawGameOver_Dead: never draws (see src/bank3e.s) */
    Joy1 = buttons;                     /* ReadJoypad */
    JoyTmp1 = 0;
    JoyTmp2 = 0;
    Joy2 = 0;
    Random();

    /* main loop, between this NMI and the next */
    if (game_over_wait) {
        if (FrameCounter >= 0x80) {
            game_over_wait = 0;
            ColdStart();
        }
    } else if (MainRequest == 1) {
        StartLevel();
    } else if (MainRequest == 2) {
        sound_play(0, 0);
        sound_play(1, 7);
        FrameCounter = 0;
        game_over_wait = 1;
    }
}
