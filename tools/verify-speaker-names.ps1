param(
    [string]$OutDir = (Join-Path $PSScriptRoot '..\work\verify-speaker-names'),
    [string]$CscPath = 'C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe'
)

$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$src = Join-Path $repo 'src\PWAATDialogueHistory\SpeakerNameTable.cs'
$out = [IO.Path]::GetFullPath($OutDir)
if (-not (Test-Path -LiteralPath $src)) { throw "SpeakerNameTable.cs not found: $src" }
if (-not (Test-Path -LiteralPath $CscPath)) { throw "csc.exe not found: $CscPath" }
New-Item -ItemType Directory -Force -Path $out | Out-Null

$programPath = Join-Path $out 'SpeakerNameVerifier.cs'
$exePath = Join-Path $out 'SpeakerNameVerifier.exe'
$program = @'
using System;
using PWAATDialogueHistory;

internal static class SpeakerNameVerifier
{
    private static int failures;

    private static void CheckVisible(int title, int sprite, int language, string expected, string label)
    {
        string actual = SpeakerNameTable.Lookup(title, language, true, sprite);
        if (actual != expected)
        {
            Console.WriteLine("FAIL " + label + " title=" + title + " sprite=" + sprite + " lang=" + language +
                              " expected=[" + expected + "] actual=[" + actual + "]");
            failures++;
        }
    }

    private static void CheckHidden(int title, int sprite, int language, string label)
    {
        string actual = SpeakerNameTable.Lookup(title, language, false, sprite);
        if (actual != "")
        {
            Console.WriteLine("FAIL " + label + " title=" + title + " sprite=" + sprite + " lang=" + language +
                              " expected=[] actual=[" + actual + "]");
            failures++;
        }
    }

    private static int Main()
    {
        int[] titles = { 0, 0, 1, 1, 2 };
        int[] sprites = { 1, 15, 1, 2, 6 };
        int[] languages = { 5, 6, 2, 0 };
        for (int i = 0; i < titles.Length; i++)
        {
            for (int j = 0; j < languages.Length; j++)
            {
                CheckVisible(titles[i], sprites[i], languages[j], "???", "question");
                CheckHidden(titles[i], sprites[i], languages[j], "hidden-question");
            }
        }

        CheckVisible(0, 2, 5, "\u6210\u6b65\u5802", "known-gs1");
        CheckVisible(1, 3, 5, "\u6210\u6b65\u5802", "known-gs2");
        CheckVisible(0, 0, 5, "", "empty-gs1-zero");
        CheckVisible(1, 42, 5, "", "empty-gs2");
        CheckHidden(1, 3, 5, "hidden-known");

        if (failures == 0)
        {
            Console.WriteLine("PASS=sprite_table_has_question_names&&hidden_name_still_empty&&known_names_preserved");
            return 0;
        }
        return 1;
    }
}
'@
[IO.File]::WriteAllText($programPath, $program, (New-Object System.Text.UTF8Encoding($false)))

& $CscPath /nologo /target:exe /codepage:65001 "/out:$exePath" $src $programPath
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $exePath
exit $LASTEXITCODE
