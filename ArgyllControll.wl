(* ::Package:: *)

(* ::Input::Initialization:: *)
getXYZ[]:=Module[{file,command},
    file=CreateFile[];
    command="/usr/local/bin/spotread -O -N -e "<>file;

    If[Run[command]==0,
        Import[file,"TSV"][[2,2;;4]],Missing["nodata"]]
]


(* ::Input::Initialization:: *)
getLab[]:=Module[{file,command},
file=CreateFile[];
command="/usr/local/bin/spotread -O -N -e "<>file;

If[Run[command]==0,
Import[file,"TSV"][[2,5;;7]],
Missing["nodata"]]
]


(* ::Input::Initialization:: *)
getAmbient[]:=Module[{file,command},
file=CreateFile[];
command="/usr/local/bin/spotread -O -N -a "<>file;

If[Run[command]==0,
Import[file,"TSV"][[2,2;;4]],
Missing["nodata"]]
]


(* ::Input::Initialization:: *)
XYZtoYxy[{x_,y_,z_}]:=XYZtoYxy[x,y,z]
XYZtoYxy[x_,y_,z_]:={y,x/Total[{x,y,z}],y/Total[{x,y,z}]}


(* ::Input::Initialization:: *)
labColor[v__]:=LABColor[{v}/100]
xyzColor[v__]:=XYZColor@(v/Total[v])
