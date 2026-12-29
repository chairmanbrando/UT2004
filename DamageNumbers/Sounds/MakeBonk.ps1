# Synthesizes Bonk.wav, the flak shell direct-hit sound (DamageNumbersOverlay.BonkSound):
# a cartoon head bonk, resynthesized from measurements of a reference clip
# (not in the repo), from scratch:
#  - a hollow tone at 325 Hz with 20 harmonics (to 6.5 kHz), at the clip's
#    measured levels: early, odd ones lead (3rd -17 dB, 5th -31 dB...);
#    by 200 ms the 3rd has faded and the 6th and 7th (~2 kHz) ring instead;
#  - its level halves in 40 ms and falls to about a quarter, then holds
#    there, wobbling either side of it (a ~48 Hz tremolo, from 100 ms) while its pitch sags to 300 Hz
#    around 200 ms and comes back part way;
#  - the knock: at the strike, a few inharmonic partials (0.5-0.8 kHz for
#    under 10 ms, 1.7-3.3 kHz for a few tens of ms), and a burst of noise
#    (~6 ms) band-passed 1-9 kHz;
#  - a faint hiss, band-passed the same, under the whole tone, following its level (the
#    clip's 7-11 kHz band sits about 55 dB under the fundamental throughout);
#  - a fade from 0.25 s, gone by 0.37 s.
# 44.1 kHz 16-bit mono, peak 0.7.
# Run: powershell -ExecutionPolicy Bypass -File MakeBonk.ps1 [out.wav] [pitch]
#   pitch: every frequency times this (default 1)
param(
    [string]$Out = (Join-Path $PSScriptRoot "Bonk.wav"),
    [double]$Pitch = 1.0
)

Add-Type -TypeDefinition @"
using System;
using System.IO;

public static class BonkSynth
{
    const int Rate = 44100;

    public static void Make(string path, double pitch)
    {
        const double len = 0.40;
        int n = (int)(Rate * len);
        double[] s = new double[n];
        Random rnd = new Random(5);
        double p1 = 0;
        // harmonic levels, dB re the fundamental, early (to 40 ms) and late
        // (from 200 ms), for k = 2..20
        double[] early = { -25, -17, -42, -31, -40, -44, -50, -52, -48, -50, -50, -54, -58, -60, -60, -62, -63, -65, -66 };
        double[] late  = { -31, -38, -33, -38, -34, -33, -45, -50, -48, -52, -58, -64, -56, -56, -62, -63, -64, -65, -66 };
        // the knock's partials: Hz, level, decay time (s)
        double[] kf0 = { 516, 703, 797, 1711, 1840, 2045, 2600, 3300 };
        double[] ka  = { 0.25, 0.18, 0.18, 0.20, 0.15, 0.15, 0.10, 0.07 };
        double[] kd  = { 0.008, 0.008, 0.007, 0.020, 0.018, 0.015, 0.012, 0.010 };
        double[] kp = new double[kf0.Length];
        double hpPrev = 0, hpOut = 0, hp = Math.Exp(-2 * Math.PI * 1000.0 / Rate);
        double lp1 = 0, lp2 = 0, lp = 1 - Math.Exp(-2 * Math.PI * 9000.0 / Rate);
        // pitch keyframes, seconds : Hz
        double[] kt = { 0, 0.15, 0.20, 0.24, 0.40 };
        double[] kf = { 325, 322, 300, 316, 310 };

        for (int i = 0; i < n; i++)
        {
            double t = (double)i / Rate;

            int k = 0;
            while (k < kt.Length - 2 && t > kt[k + 1]) k++;
            double u = (t - kt[k]) / (kt[k + 1] - kt[k]);
            u = 0.5 - 0.5 * Math.Cos(Math.PI * Math.Min(1, Math.Max(0, u)));
            double f = pitch * (kf[k] + (kf[k + 1] - kf[k]) * u);
            p1 += 2 * Math.PI * f / Rate;

            // falls fast, then holds at about a quarter
            double level = 0.8 * Math.Exp(-24 * t) + 0.2 * (1 - Math.Exp(-t / 0.03));
            // the wobble, either side of that, deepening in from 95 to 125 ms
            double depth = 0.5 * Math.Min(1, Math.Max(0, (t - 0.095) / 0.03));
            level *= 1 + depth * Math.Sin(2 * Math.PI * 48 * (t - 0.095));
            // the fade
            if (t > 0.25)
                level *= 0.5 + 0.5 * Math.Cos(Math.PI * Math.Min(1, (t - 0.25) / 0.12));

            double m = Math.Min(1, Math.Max(0, (t - 0.04) / 0.16));
            m = m * m * (3 - 2 * m);
            double v = Math.Sin(p1);
            for (int h = 2; h <= 20; h++)
            {
                double db = early[h - 2] + (late[h - 2] - early[h - 2]) * m;
                v += Math.Pow(10, db / 20) * Math.Sin(h * p1);
            }
            v *= level;

            for (int j = 0; j < kf0.Length; j++)
            {
                kp[j] += 2 * Math.PI * kf0[j] * pitch / Rate;
                v += ka[j] * Math.Exp(-t / kd[j]) * Math.Sin(kp[j]);
            }

            // noise, band-passed 1-9 kHz: the strike's burst, and the hiss
            double wn = rnd.NextDouble() * 2 - 1;
            hpOut = hp * (hpOut + wn - hpPrev);
            hpPrev = wn;
            lp1 += lp * (hpOut - lp1);
            lp2 += lp * (lp1 - lp2);
            v += lp2 * (0.4 * Math.Exp(-t / 0.006) + 0.008 * level);
            if (t < 0.0005) v *= t / 0.0005;
            s[i] = v;
        }
        double pk = 0;
        for (int i = 0; i < n; i++) pk = Math.Max(pk, Math.Abs(s[i]));
        double scale = 0.7 / pk;

        using (BinaryWriter w = new BinaryWriter(File.Create(path)))
        {
            int bytes = n * 2;
            w.Write(new char[] { 'R', 'I', 'F', 'F' }); w.Write(36 + bytes);
            w.Write(new char[] { 'W', 'A', 'V', 'E' });
            w.Write(new char[] { 'f', 'm', 't', ' ' }); w.Write(16);
            w.Write((short)1); w.Write((short)1); w.Write(Rate); w.Write(Rate * 2);
            w.Write((short)2); w.Write((short)16);
            w.Write(new char[] { 'd', 'a', 't', 'a' }); w.Write(bytes);
            for (int i = 0; i < n; i++)
                w.Write((short)Math.Round(s[i] * scale * 32767));
        }
    }
}
"@

[BonkSynth]::Make($Out, $Pitch)
"Wrote $Out"
