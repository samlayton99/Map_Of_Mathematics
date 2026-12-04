"""Draw the IVT reading diagram from its checked DSL source.

Requires matplotlib and the same local Lean/mathlib setup as print_graph.py.
Run with no arguments from any directory.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import sys
import matplotlib
matplotlib.use("Agg")
from matplotlib import pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]))
from print_graph import export
from visualizer.dag import render

INK = "#172d36"
QUIET = "#4c6069"
TEAL = "#166861"
GOLD = "#92531f"
BLUE = "#405e9b"
WIRE = "#617681"


def draw(graph):
    nodes = {n["id"]: n for n in graph["nodes"]}
    def code(i):
        return nodes[i]["dsl"]

    # The schematic is editorial. Fail if a changed binding or goal would make
    # this reading misleading. The expanded graph is drawn from all edges.
    expected = ["bind a : ℝ;", "bind b : ℝ;", "bind f : ℝ → ℝ;",
                "assume hab : a ≤ b;", "assume hf : ContinuousOn f (Set.Icc a b);",
                "forall t : ℝ,", "if ht : f a ≤ t ∧ t ≤ f b then",
                "all {", "assert f a ≤ t", "assert t ≤ f b", "exists x : ℝ,",
                "all {", "assert x ∈ Set.Icc a b", "assert f x = t"]
    if [n["dsl"] for n in graph["nodes"]] != expected:
        raise ValueError("The checked clauses changed; review their schematic grouping.")
    edges = {(e["source"], e["target"], e["kind"]) for e in graph["edges"]}
    if not {("T6","T8","reference"), ("T6","T9","reference"),
            ("T1","T9","reference"), ("T2","T6","scope")} <= edges:
        raise ValueError("The witness or its scope has changed.")

    plt.rcParams.update({"font.family":"DejaVu Sans", "mathtext.fontset":"stix",
                         "svg.fonttype":"path", "svg.hashsalt":"ivt-diagram"})
    fig = plt.figure(figsize=(12,7.8), facecolor="white")
    ax = fig.add_axes([0,0,1,1], xlim=(0,1200), ylim=(780,0), frameon=False)
    ax.axis("off")
    def txt(x,y,s,size=12, color=INK, **kw):
        return ax.text(x,y,s,fontsize=size,color=color,va="center",**kw)
    def line(x1,y1,x2,y2,c= WIRE, lw=1, **kw):
        ax.plot([x1,x2],[y1,y2],color=c,lw=lw,**kw)
    def arrow(x1,y1,x2,y2, path=None):
        ax.add_patch(FancyArrowPatch((x1,y1),(x2,y2),connectionstyle=path or 'arc3',
                      arrowstyle='-|>',mutation_scale=13,lw=1.35,color=WIRE))
    def mono(x,y,s,sz=9,**kw):
        return txt(x,y,s,sz,QUIET,fontfamily="DejaVu Sans Mono",**kw)
    def box(cx,y,w,h,tag,caption,formula,dsl):
        c,bg,border={"BIND":(TEAL,"#eef8f4","#97c4b9"),
                     "ASSERT":(GOLD,"#fdf7ec","#ddc49e")}[tag]
        ax.add_patch(FancyBboxPatch((cx-w/2,y),w,h,boxstyle="round,pad=0,rounding_size=21",
                                    facecolor=bg,edgecolor=border,lw=1.1))
        txt(cx,y+17,caption,10,c,ha="center",weight="semibold")
        txt(cx,y+h/2+2,formula,19,ha="center")
        mono(cx,y+h-16,dsl,8.8,ha="center")

    txt(48,49,"Intermediate value theorem",28,fontfamily="DejaVu Serif")
    txt(49,91,"A continuous function on a real interval attains every height between its endpoint values.",
        13,QUIET)
    line(47,122,1153,122,"#c4cfd3",0.85)
    line(504,145,504,731,"#d7dfe2",0.85)
    txt(48,156,"Context",19,fontfamily="DejaVu Serif")
    txt(539,156,"Target",19,fontfamily="DejaVu Serif")
    txt(48,197,"Fix the endpoints and the function.",12,TEAL,weight="semibold")
    txt(48,234,r"$a,b\in\mathbb{R}\qquad f:\mathbb{R}\to\mathbb{R}$",19)
    mono(48,264,code("H1")+"  "+code("H2")+"  "+code("H3"),8.6)
    txt(48,312,"Assume",12,GOLD,weight="semibold")
    txt(48,346,r"$a\leq b$",18)
    mono(48,371,code("H4"),8.8)
    txt(48,409,r"$f$ is continuous on $[a,b]$.",15)
    mono(48,436,code("H5"),8.8)

    # One illustrative function with exactly three preimages of the marked height.
    left,right=102,446
    X=lambda v: left+(right-left)*v
    Y=lambda v: 661-178*v
    grid=np.linspace(0,1,401)
    ax.plot(X(grid),Y(.5-.32*np.cos(3*np.pi*grid)),color=INK,lw=2.15)
    line(left-8,668,right+9,668,"#a6b5bb",.9)
    line(left-8,Y(.5),right+9,Y(.5),BLUE,1,ls=(0,(4,3)))
    txt(left-19,Y(.5),r"$t$",15,BLUE,ha="right")
    for v,label,dx,dy in [(0,r"$f(a)$",0,-17),(1,r"$f(b)$",0,-16)]:
        yy=Y(.5-.32*np.cos(3*np.pi*v))
        line(X(v),yy,X(v),668,"#b6c2c6",.85,ls=(0,(2,3)),zorder=0)
        ax.scatter([X(v)],[yy],s=18,color=INK,zorder=3)
        txt(X(v)+dx,yy+dy,label,13,ha="center")
    for v,lab in [(0,'a'),(.5,'x'),(1,'b')]:
        txt(X(v),683,'$'+lab+'$',16,TEAL if lab=='x' else INK,ha="center")
    line(X(.5),Y(.5),X(.5),668,TEAL,1,ls=(0,(3,3)))
    for v in [1/6,.5,5/6]:
        ax.scatter([X(v)],[Y(.5)],s=40,facecolor=TEAL if v==.5 else "white",
                   edgecolor=TEAL,lw=1.3,zorder=4)
    txt(48,725,"Any one of the three crossings can supply x.",10.7,QUIET)

    mid=842
    box(mid,188,267,76,"BIND","Choose any height",r"$\forall\,t\in\mathbb{R}$",code("T1"))
    arrow(mid,265,mid,284)
    box(mid,285,362,78,"ASSERT","within this range",r"$f(a)\leq t\leq f(b)$",code("T2"))
    arrow(mid,364,mid,412)
    txt(mid+14,388,"then",10,BLUE)
    box(mid,414,270,83,"BIND","There exists a point",r"$\exists\,x\in\mathbb{R}$",code("T6"))
    line(mid,498,mid,517)
    ax.scatter([mid],[523],s=32,color=BLUE,zorder=4)
    txt(mid+15,524,"both hold for this x",10,BLUE)
    # The conjunction forks into two obligations owned by the same witness.
    ax.plot([mid,mid,674],[524,548,548],color=WIRE,lw=1.35)
    line(mid,548,1006,548)
    arrow(674,548,674,574)
    arrow(1006,548,1006,574)
    box(674,576,259,88,"ASSERT","Location",r"$a\leq x\leq b$",code("T8"))
    box(1006,576,244,88,"ASSERT","Value",r"$f(x)=t$",code("T9"))
    txt(839,714,"The choice of x may depend on t.",12,TEAL,ha="center")

    for fmt in ("svg","png","pdf"):
        fig.savefig(HERE/("intermediate-value."+fmt),dpi=160,facecolor="white")
    plt.close(fig)


if __name__ == "__main__":
    args=SimpleNamespace(file=HERE/"IVT.lean", decl="ivtReal", mathlib=True,
                         title="Intermediate value theorem · expanded clauses", imports=[])
    with TemporaryDirectory() as tmp:
        graph=export(args, Path(tmp))
    draw(graph)
    (HERE/"expanded-clauses.svg").write_text(render(graph,".svg"))
