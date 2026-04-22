(* ::Package:: *)

(* 
   ArgyllControll.wl 
   Legacy shim for Argyll package. 
*)

Get[FileNameJoin[{DirectoryName[$InputFileName], "Argyll.wl"}]]

getXYZ[type_:"WhiteLED"] := Argyll`ArgyllRead["XYZ", Argyll`DisplayType -> type]
getLab[type_:"WhiteLED"] := Argyll`ArgyllRead["Lab", Argyll`DisplayType -> type]
getAmbient[] := Argyll`ArgyllRead["Ambient"]

XYZtoYxy = Argyll`XYZtoYxy;

(* Color Conversion Helpers *)
labColor[v__] := LABColor[{v}/100]
xyzColor[v__] := XYZColor@(v/Total[v])
