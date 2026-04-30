;; NAME:
;;     dbscann 
;; PURPOSE:
;;     To determine the density-based clustering of a 2-D dataset using DBSCAN with eps circle and min points as inputs
;;      
;; SAMPLE CALLING SEQUENCE:
;;     dbscann, aa, eps, min_pts, cc
;;
;; INPUTS:
;;     aa: 2-colum array of the data points
;;     eps: value of the eps circle radius
;;     min_pts: minimum no. of points within the eps circle for the central point to be assigned as a core point
;;
;; OUTPUTS:
;;    cc: 4-column array where,
;;    cc[0:1, *] contains x, y co-ordinates, 
;;    cc[2, *] contains values 1 or -1 for core and border/noise points, respectively,
;;    cc[3, *] contains cluster index starting with 1 (-1 for noise points) 
;;
;; EXAMPLE PROGRAM AND PLOT RESULTS:
;;
;;  aa = fltarr(4, 750)
;;  close,1
;;  openr,1,'dbscan_input_data.txt'
;;  readf,1,aa
;;  close,1
;;
;;  eps = 0.3
;;  min_pts = 10
;;  dbscann, aa, eps, min_pts, cc
;;
;;  ctp = 255/float(max(cc[3, *]) + 1) ;; for colour step size
;;  plot, [0, 0], [0, 0], /xst, /yst, xrange = [min(cc[0, *]) - 0.1*abs(min(cc[0, *])), max(cc[0, *]) + 0.1*abs(max(cc[0, *]))], yrange = [min(cc[1, *]) - 0.1*abs(min(cc[1, *])), max(cc[1, *]) + 0.1*abs(max(cc[1, *]))]
;;  my_color
;;  loadct, 34, /silent
;;		for j = 1, max(cc[3, *]) do begin
;;		  q1 = where(cc[2, *] eq 1 and cc[3, *] eq j, w1)
;;		  q2 = where(cc[2, *] eq -1 and cc[3, *] eq j, w2)
;;	            if w1 gt 0 then oplot, cc[0, q1], cc[1, q1], psym = 4, color = (10 + ctp*j) 
;; 	            if w2 gt 0 then oplot, cc[0, q2], cc[1, q2], psym = 1, color = (10 + ctp*j)     
;;    	        endfor
;;  s1 = where(cc[3, *] eq -1, n1)
;;  if n1 gt 0 then oplot, cc[0, s1], cc[1, s1], psym = 7, color = 255
;;  loadct, 0, /silent
;;
;;
;;  
;; History: 
;;     Written by Rohan E. Louis, 18 Sep 2025
;;


pro dbscann, aa, eps, min_pts, cc

nn = n_elements(aa[0, *])

bb = fltarr(5, nn)
bb[3:4, *] = -1
bb[0:1, *] = aa[0:1, *]

for i = 0, nn - 1 do begin
  ds = sqrt((bb[0, i] - bb[0, *])^2 + (bb[1, i] - bb[1, *])^2)
  s1 = where(ds le eps, n1)
  if n1 ge min_pts then bb[2, i] = 1 else bb[2, i] = -1
endfor

a1 = where(bb[2,*] eq 1, t1)
a2 = where(bb[2,*] eq -1, t2)

;;;------------Main Code Block to assign cluster index and separate border points from noise points-----------

if t1 gt 0 then begin		;;; If data does not contain any core points then exit

flg = 1
bb[3, a1[0]] = 0
bb[4, a1[0]] = 1
cn = 1
cnt = 0
 
while flg eq 1 do begin
  p1 = where(bb[3, *] eq 0 and bb[4, *] gt 0, m1)
  
  if m1 gt 0 then begin
  cx = bb[0, p1[0]]
  cy = bb[1, p1[0]]
  
  p2 = where(bb[4, *] eq -1, m2)
  ds = sqrt((cx - bb[0, p2])^2 + (cy - bb[1, p2])^2)
  p3 = where(ds le eps, m3)
  
    if m3 gt 0 and bb[2, p1[0]] eq 1 then begin
    
    bb[3, p2[p3]] = 0
    bb[4, p2[p3]] = cn
        
    endif else bb[3, p2[p3]] = 1
    
    bb[3, p1[0]] = 1
      
  endif else begin
  p4 = where(bb[2, *] eq 1 and bb[4, *] eq -1, m4)
    if m4 gt 0 then begin
      cn = cn + 1
      bb[3, p4[0]] = 0
      bb[4, p4[0]] = cn
       
    endif else flg = 0
 
  endelse
  
cnt = cnt + 1

endwhile

cc = fltarr(4, nn)
cc[0:2, *] = bb[0:2, *]
cc[3, *] = bb[4, *]

endif

;;;-------------------------------------------------------------------------------------------------------------

end