(* ::Package:: *)

BeginPackage["Argyll`"]

Argyll::usage = "Argyll` is a package for colorimetric IO via Argyll CMS."

$ArgyllPath::usage = "$ArgyllPath is the path to the Argyll CMS executables."

ArgyllRead::usage = "ArgyllRead[mode] reads colorimetric data from the device. Mode can be \"XYZ\", \"Lab\", or \"Ambient\"."

ArgyllExportSpectrum::usage = "ArgyllExportSpectrum[file, data] exports a list of spectral data to an Argyll .sp file."

CalibrationFile::usage = "Option for ArgyllRead to specify a .ccss or .ccmx calibration file (-X)."
DisplayType::usage = "Option for ArgyllRead to specify display technology (-y)."
RefreshSync::usage = "Option for ArgyllRead to synchronize with display refresh (-Y)."

Begin["`Private`"]
(* --- Configuration --- *)

If[!ValueQ[$ArgyllPath] || $ArgyllPath === $Failed,
    $ArgyllPath = Catch[
        If[StringQ[Environment["ARGYLL_PATH"]], Throw[Environment["ARGYLL_PATH"]]];

        With[{
            exe = If[$OperatingSystem === "Windows", "spotread.exe", "spotread"],
            paths = Switch[$OperatingSystem,
                "MacOSX", {"/opt/homebrew/bin", "/usr/local/bin"},
                "Unix", {"/usr/local/bin", "/usr/bin"},
                "Windows", {"C:\\ArgyllCMS\\bin"},
                _, {}
            ]
        },
            First[
                Select[
                    Append[FileNameJoin[{#, exe}] & /@ paths, FindExecutable[exe]],
                    FileExistsQ
                ],
                $Failed
            ]
        ]
    ]
];

$displayTypes = <|
    "CRT" -> "c", "LCD" -> "l", "Laptop" -> "L", "Projector" -> "p",
    "WhiteLED" -> "L", "RGPhosphor" -> "G", "OLED" -> "o", "Plasma" -> "P", "Burst" -> "b"
|>;

(* --- Core Measurement Logic --- *)

Options[ArgyllRead] = {
    CalibrationFile -> None,
    DisplayType -> "WhiteLED",
    RefreshSync -> False
};

ArgyllRead[mode_String, opts:OptionsPattern[]] := Module[{
    file = CreateTemporary[],
    flags,
    res,
    argMode,
    calFile = OptionValue[CalibrationFile]
},
    argMode = Switch[ToLower[mode],
        "xyz", "-e",
        "lab", "-e",
        "ambient", "-a",
        "projector", "-p",
        _, "-e"
    ];

    flags = {
        "-O", "-N",
        argMode,
        "-y", Lookup[$displayTypes, OptionValue[DisplayType], "L"]
    };
    
    If[StringQ[calFile] && FileExistsQ[calFile],
        AppendTo[flags, "-X"];
        AppendTo[flags, calFile];
    ];
    
    If[TrueQ[OptionValue[RefreshSync]], AppendTo[flags, "-Y R"]];
    
    res = RunProcess[Flatten[{$ArgyllPath, flags, file}]];
    
    If[res["ExitCode"] === 0 && FileExistsQ[file],
        With[{data = Import[file, "TSV"]},
            DeleteFile[file];
            If[Length[data] >= 2,
                Switch[ToLower[mode],
                    "xyz" | "ambient" | "projector", data[[2, 2;;4]],
                    "lab", data[[2, 5;;7]],
                    _, data[[2]]
                ],
                $Failed
            ]
        ],
        If[FileExistsQ[file], DeleteFile[file]];
        $Failed
    ]
]

(* --- Utilities --- *)

XYZtoYxy[{x_, y_, z_}] := {y, x/Total[{x, y, z}], y/Total[{x, y, z}]}
XYZtoYxy[x_, y_, z_] := XYZtoYxy[{x, y, z}]

End[]

EndPackage[]
