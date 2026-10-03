# README
To run this document, run these commands separately on a cmd prompt. Otherwise, 
it will not compile correctly.

rm -f *.aux *.bbl *.blg *.toc *.out *.lof *.lot *.acn *.acr *.alg *.glg *.glo *.gls *.run.xml
latexmk -c
pdflatex main.tex
bibtex main
pdflatex main.tex
pdflatex main.tex

This information is contained in run.bat. Please run run.bat for easy compilation.