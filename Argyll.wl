(* ::Package:: *)

BeginPackage["Argyll`"]

ArgyllRead::usage = "ArgyllRead[mode] reads colorimetric data. Mode: \"Emissive\", \"Ambient\", \"Projector\"."
XYZtoYxy::usage = "XYZtoYxy[xyz] converts XYZ to Yxy."
ArgyllLABColor::usage = "ArgyllLABColor[data] converts measurement data to a Wolfram LABColor object."
ArgyllXYZColor::usage = "ArgyllXYZColor[data] converts measurement data to a Wolfram XYZColor object."
ArgyllInformation::usage = "ArgyllInformation[] returns an association with Argyll version details."
getXYZ::usage = "getXYZ[type] is a legacy alias for ArgyllRead[\"Emissive\"]."
getLab::usage = "getLab[type] is a legacy alias for ArgyllRead[\"Emissive\"]."
getAmbient::usage = "getAmbient[] is a legacy alias for ArgyllRead[\"Ambient\"]."
$ArgyllPath::usage = "Path to spotread executable."
$Debug::usage = "$Debug is a boolean flag for verbose output."

Begin["`Private`"]

$Debug = False;

(* --- Setup --- *)
findArgyll[] := Catch[
    If[StringQ[Environment["ARGYLL_PATH"]], Throw[Environment["ARGYLL_PATH"]]];
    First[Select[{
        "/usr/local/argyll/bin/spotread", "/usr/local/bin/spotread", 
        "/opt/homebrew/bin/spotread", "/usr/bin/spotread"}, 
        FileExistsQ], $Failed]
]

If[!ValueQ[$ArgyllPath] || !FileExistsQ[ToString[$ArgyllPath]] || DirectoryQ[$ArgyllPath], 
    $ArgyllPath = findArgyll[]
];

$types = <|"CRT"->"c", "LCD"->"l", "Laptop"->"L", "Projector"->"p", "WhiteLED"->"e", "RGPhosphor"->"2", "OLED"->"o", "Plasma"->"m"|>;

(* --- Core --- *)
Options[ArgyllRead] = {CalibrationFile -> None, DisplayType -> "WhiteLED", RefreshSync -> False};

ArgyllRead[mode_String:"Emissive", opts:OptionsPattern[]] := Module[{
    file = CreateTemporary[], res, out,
    flags = {
        "-v", "-O", "-N", "-T",
        Switch[ToLowerCase[mode], "ambient", "-a", "projector", "-p", _, "-e"],
        "-y", Lookup[$types, OptionValue[DisplayType], "e"]
    }
},
    With[{cal = OptionValue[CalibrationFile]}, If[StringQ[cal] && FileExistsQ[cal], AppendTo[flags, {"-X", cal}]]];
    If[TrueQ[OptionValue[RefreshSync]], AppendTo[flags, {"-Y", "r"}]];
    
    If[TrueQ[$Debug], Print["Running: ", StringRiffle[Flatten[{$ArgyllPath, flags, file}], " "]]];
    
    res = RunProcess[Flatten[{$ArgyllPath, flags, file}]];
    
    If[!AssociationQ[res], (If[FileExistsQ[file], DeleteFile[file]]; Return[$Failed])];
    
    out = StringJoin[Replace[{res["StandardOutput"], res["StandardError"]}, Except[_String] -> "", {1}]];
    
    If[StringContainsQ[out, "Result is XYZ"],
        parseOutput[out, If[FileExistsQ[file], Import[file, "Table"], {}], ToLowerCase[mode], file],
        (If[FileExistsQ[file], DeleteFile[file]]; $Failed)
    ]
]

(* --- Helpers --- *)
parseOutput[text_, table_, mode_, file_] := Module[{ext, xyz, lab},
    If[FileExistsQ[file], DeleteFile[file]];
    ext[ptrn_] := ToExpression /@ Flatten[StringCases[text, RegularExpression[ptrn] :> {"$1", "$2", "$3", "$4", "$5"}]];
    
    xyz = If[Length[table] >= 2, table[[2, 2;;4]], With[{v = ext["(?i)Result is XYZ:\\s*([0-9.-]+)\\s+([0-9.-]+)\\s+([0-9.-]+)"]}, If[Length[v] >= 3, Take[v, 3], Missing[]]]];
    lab = If[Length[table] >= 2, table[[2, 5;;7]], With[{v = ext["(?i)D50 Lab:\\s*([0-9.-]+)\\s+([0-9.-]+)\\s+([0-9.-]+)"]}, If[Length[v] >= 3, Take[v, 3], Missing[]]]];
    
    <|
        "XYZ" -> xyz, "Yxy" -> XYZtoYxy[xyz], "Lab" -> lab,
        "Luminance" -> If[mode === "ambient", 
            First[ext["(?i)Ambient\\s*=\\s*([0-9.]+)\\s*Lux"] /. {} -> {If[ListQ[xyz], xyz[[2]], Missing[]]}], 
            If[ListQ[xyz], xyz[[2]], Missing[]]],
        "Units" -> If[mode === "ambient", "Lux", "cd/m^2"],
        "CCT" -> First[ext["(?i)CCT\\s*=\\s*([0-9.]+)\\s*K"] /. {} -> {Missing[]}],
        "Duv" -> First[ext["(?i)Duv\\s*([0-9.+-]+)"] /. {} -> {Missing[]}]
    |>]

ArgyllInformation[] := Module[{res, info = <||>},
    res = RunProcess[{$ArgyllPath, "-?"}];
    If[AssociationQ[res],
        info["Version"] = First[StringCases[res["StandardOutput"], RegularExpression["(?i)Version\\s+([0-9.]+)"] -> "$1"], Missing[]];
    ];
    info
]

XYZtoYxy[{x_, y_, z_}] := {y, x/Total[{x,y,z}], y/Total[{x,y,z}]}
XYZtoYxy[___] := Missing[]

ArgyllLABColor[v_Association] := ArgyllLABColor @@ v["Lab"]
ArgyllLABColor[l_, a_, b_] := LABColor[l/100, a/100, b/100]
ArgyllLABColor[___] := $Failed

ArgyllXYZColor[v_Association] := ArgyllXYZColor @@ v["XYZ"]
ArgyllXYZColor[x_, y_, z_] := With[{vals = {x, y, z}}, XYZColor[vals/Total[vals]]]
ArgyllXYZColor[___] := $Failed

(* Legacy Aliases *)
Argyll`getXYZ[type_:"WhiteLED"] := ArgyllRead["Emissive", DisplayType -> type]
Argyll`getLab[type_:"WhiteLED"] := ArgyllRead["Emissive", DisplayType -> type]
Argyll`getAmbient[] := ArgyllRead["Ambient"]

End[]
EndPackage[]
