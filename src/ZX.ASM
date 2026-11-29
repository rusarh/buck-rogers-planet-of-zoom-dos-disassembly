
; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°
;
;                         Program segment
;
; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°

; Coordinates of picture itself are given with by resolution:
;     X = 0 until 159 of point (i.e. 2 units to byte)
;     Y = 0 until 199 (i.e. 1 unit to 1 of line)

KORIG    EQU       4db0h                    ; correction of addresses program. of segment
HI       EQU       256
OBZOR    EQU       56                       ; number of lines to horizon
MAXOBJ   EQU       16                       ; maximal number of object in table
MAXFAZE  EQU       9                        ; max. number of phase of object

bit0     EQU       1
bit1     EQU       2
bit2     EQU       4
bit3     EQU       8
bit4     EQU       10h
bit5     EQU       20h
bit6     EQU       40h
bit7     EQU       80h

Code     SEGMENT
         ASSUME    cs:Code
         ORG       100h

Start    PROC      FAR

; ------ of initialization of data of segment

l4eb0:
         ASSUME    ds:Code
         mov       ax,cs

         add       ax,(offset(CodeEnd-Start)+10fh)/16 + (offset(Data2End-Data2Str)+0fh)/16
;         add AX,233h

         mov       ds,ax
         ASSUME    ds:Data

; ------ of initialization of stack

         mov       ax,cs

         add       ax,(offset(CodeEnd-Start)+10fh)/16 + (offset(Data2End-Data2Str)+0fh)/16 + (offset(DataEnd-DataStrt)+0fh)/16 - 0a0h
;         add AX,0e10h

         cli
         mov       ss,ax
         mov       sp,1000h
         sti

; ------ of initialization of segment ES (of setting to video memory)

         mov       ax,0b800h
         mov       es,ax

; ------ START of program (of correction of segment CS)

         mov       ax,cs
         sub       ax,KORIG/16
         push      ax
         mov       ax,offset Start1 + KORIG
         push      ax
         ret

Start    ENDP

         nop
         nop
         nop

; -----------------------------------------------------------------------------
;    input of character from of buffer keyboard and if any of interrupt of program
; -----------------------------------------------------------------------------
; Input: DS:BX=address in of buffer keyboard
; Input:AX=character from of buffer keyboard
; -----------------------------------------------------------------------------

l4ed6    PROC      NEAR

         mov       ax,ds:[bx]               ; character from of buffer keyboard
         and       ah,0ffh                  ; (it is slightly nonsense)
         dec       ah                       ; is scan code 1 = key ESC ?
         jz        l4ee3                    ; is ESC - of interrupt of program
         mov       ax,ds:[1eh]              ; character from of buffer keyboard
         ret

l4ed6    ENDP

l4ee3    PROC      FAR

; ------ end of program

         mov       ax,3                     ; standard videomode 3
         int       10h                      ; return of videomode
         mov       al,ds:[17h]              ; status of capslock keyboard
         and       al,0dfh                  ; turning off NUM LOCK
         mov       ds:[17h],al              ; new state of capslock
         mov       ax,cs                    ; CS
         add       ax,KORIG/16              ; return of original CS
         push      ax                       ; it is segment return addresses
         mov       ax,offset l4efe          ; offset return addresses - INT 20h
         push      ax                       ; offset return addresses
         ret                                ; jump to instruction INT 20h

         nop
         nop
         nop

l4efe:   int       20h                      ; end of program

l4ee3    ENDP

l4f00    db        0fh,8eh,0d0h,0b8h,0,10h,8bh,0e0h ; (???)

; -----------------------------------------------------------------------------
;    START of program
; -----------------------------------------------------------------------------

; ------ of initialization of videomode

Start1:  mov       ax,4
         sti
         int       10h                      ; initialization of videomode 4

         call      l5173                    ; building of table of addresses of lines

; ------ of initialization of pointers of maximal and of achieved score

         mov       cx,4                     ; length of one variables
         mov       si,0                     ; initial offset
l4f17:   mov       byte ptr ds:[si+da76e],0 ; zeroing of maximal score
         mov       byte ptr ds:[si+da772],0 ; zeroing of achieved score
         inc       si                       ; increase of pointer
         loop      l4f17                    ; next byte score

; ------ of initialization of scene, of interrupt of game

l4f24:   jmp       l5624                    ; initialization of scene

; -----------------------------------------------------------------------------
;    basic cycle of handling of game
; -----------------------------------------------------------------------------
;þ
l4f27    PROC      NEAR

; ------ basic cycle of game

         mov       ax,1000h
         mov       sp,ax                    ; stack
         call      l6190                    ; input from keyboard or of joystick
         call      l5a0e                    ; shift of base at of shift of rocket
         call      l5195                    ; handling of shift ground
         call      l67d0                    ; handling of game melody
         call      l5b80                    ; (?) display and handling of all of object
         call      l500d                    ; handling of movement of plane
         call      l5e36                    ; generation shot
         call      l60d2                    ; generation gates
         call      l5e87                    ; generation of disk (small UFO)
         call      l55e7                    ; generation of big UFO
         call      l6418                    ; handling of hit of enemy with shots
         call      l6347                    ; reading and display score
         call      l4f61                    ; reading and display of fuel
         call      l54bf                    ; generation bombs of big UFO
         call      l553a                    ; generation bombs gates
         call      l53f8                    ; generation space of ship and bombs
         call      l53b0                    ; generation new stars (scene X.3)
         jmp       l4f27                    ; new cycle

l4f27    ENDP

; -----------------------------------------------------------------------------
;    handling indication of fuel
; -----------------------------------------------------------------------------

; ------ test, whether remaining some fuel

l4f61    PROC      NEAR

         mov       al,ds:[da74e]            ; stock of fuel (byte 2)
         or        al,ds:[da74d]            ; stock of fuel (byte 1)
         or        al,ds:[da74c]            ; stock of fuel (byte 0)
         jnz       l4f6f                    ; remaining some fuel
l4f6e:   ret

; ------ of decrease of stock of fuel

l4f6f:   mov       al,ds:[da758]            ; speed of flight (30 until 120)
         xor       al,0ffh
         inc       al                       ; negation of speed
         mov       ah,0
         mul       byte ptr ds:[d0018]      ; speed of decrease of fuel
         sub       word ptr ds:[da74c],ax   ; decrease of stock of fuel
         jnc       l4f6e                    ; not transfer
         sbb       byte ptr ds:[da74e],0    ; transfer HIGH
         jnc       l4f94                    ; not transfer
         mov       word ptr ds:[da74c],0    ; resetting of stock of fuel
         mov       byte ptr ds:[da74e],0

; ====== here itself calls display of fuel at initialization

; ------ erase of pointer of fuel

l4f94:   mov       dl,4                     ; number of videolines
         mov       si,34                    ; number initial lines
l4f99:   mov       bx,si                    ; number of videoline
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address lines in of video memory
         add       bx,7                     ; + initial position
         mov       cx,66                    ; length of pointer
         mov       al,0                     ; black color
l4fa9:   mov       es:[bx],al               ; erase
         inc       bx
         loop      l4fa9                    ; next byte
         inc       si                       ; pointer of numbers lines
         dec       dl                       ; counter of lines to display
         jnz       l4f99                    ; display next lines

; ------ determination of length of pointer of fuel

         mov       al,ds:[da74e]            ; pointer of fuel
         cmp       al,80h                   ; exceeded length ?
         jb        l4fbd                    ; length OK
         mov       al,7fh                   ; limit amount of fuel
l4fbd:   mov       ah,0
         mov       word ptr ds:[da716],ax   ; length of pointer of fuel

; ------ display of pointer of fuel

         mov       dl,2                     ; number of lines to display
         mov       si,35                    ; initial line
l4fc7:   mov       bx,si                    ; number of videoline
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address of videoline
         add       bx,8                     ; + initial position
         mov       al,0aah                  ; purple color
         mov       cx,word ptr ds:[da716]   ; length of pointer of fuel
         shr       cx,1                     ; length of pointer of fuel / 2
         jz        l4fe2                    ; not fuel
l4fdc:   mov       es:[bx],al               ; erase of byte
         inc       bx
         loop      l4fdc                    ; next byte to in line
l4fe2:   test      byte ptr ds:[da716],1    ; odd position ?
         jz        l4fee                    ; even position
         mov       al,0a0h                  ; half position
         mov       es:[bx],al               ; last byte
l4fee:   inc       si                       ; increase of pointer of videoline
         dec       dl                       ; counter of lines to display
         jnz       l4fc7                    ; next line

; ------ notification about of lack of fuel

l4ff3:   cmp       byte ptr ds:[da74e],16   ; is still enough of fuel ?
         jae       l500c                    ; is enough of fuel
         mov       si,offset d0019          ; text - little of fuel
         call      l5a61                    ; display of text DS:SI
         cmp       byte ptr ds:[da74e],6    ; is very little of fuel ?
         jae       l500c                    ; fuel OK
         mov       al,6                     ; number melody - fuel occurred
         call      l680e                    ; sound indication - not fuel
l500c:   ret

l4f61    ENDP

; -----------------------------------------------------------------------------
;        handling of movement of plane
; -----------------------------------------------------------------------------

l500d    PROC      NEAR

         call      l50af                    ; erase of plane itself with shadow

; ------ of resolution of command for direction left/right

         test      byte ptr ds:[da736],80h  ; command right ?
         jz        l5026                    ; right
         test      byte ptr ds:[da736],10h  ; command left ?
         jz        l503a                    ; left
         mov       byte ptr ds:[da740],1    ; otherwise direction direct
         jmp       short l504b
         nop

; ------ plane right

l5026:   mov       byte ptr ds:[da740],2    ; direction of movement of plane right
         mov       al,ds:[da759]            ; position of plane horizontally X
         add       al,5                     ; increase position of plane
         cmp       al,186                   ; maximal position
         ja        l504b                    ; is already right edge
         mov       ds:[da759],al            ; new position of plane X
         jmp       short l504b
         nop

; ------ plane left

l503a:   mov       byte ptr ds:[da740],0    ; direction of movement of plane left
         mov       al,ds:[da759]            ; position of plane X
         sub       al,5                     ; decrease position of plane
         cmp       al,40                    ; minimal position 40
         jb        l504b                    ; is already left edge
         mov       ds:[da759],al            ; new position of plane X

; ------ of resolution of command down/up

l504b:   test      byte ptr ds:[da736],4    ; command up ?
         jz        l5065                    ; is command up
         test      byte ptr ds:[da736],8    ; command down ?
         jnz       l5097                    ; not command down

; ------ command down - of decrease of speed

         mov       al,ds:[da75a]            ; position of plane vertically Y
         add       al,5                     ; shift of plane down
         cmp       al,104                   ; maximal line 104
         jae       l5087                    ; is already bottom edge - of deceleration
         jmp       short l506e
         nop

; ------ command up - increase of speed

l5065:   mov       al,ds:[da75a]            ; position of plane vertically Y
         sub       al,5                     ; shift of plane up
         cmp       al,79                    ; maximal line 79
         jb        l5074                    ; is already top edge - of acceleration
l506e:   mov       byte ptr ds:[da75a],al   ; new vertical position of plane Y
         jmp       short l5097
         nop

; ------ of acceleration of flight

l5074:   inc       byte ptr ds:[da758]      ; increase of speed of flight
         cmp       byte ptr ds:[da758],120  ; maximal speed 120
         jbe       l5097                    ; speed OK
         mov       byte ptr ds:[da758],120  ; limit of speed
         jmp       short l5097
         nop

; ------ of deceleration of flight

l5087:   dec       byte ptr ds:[da758]      ; decrease of speed of flight
         mov       al,ds:[da758]            ; speed of flight
         cmp       al,30                    ; minimal speed 30
         jae       l5097                    ; OK
         mov       al,30
         mov       ds:[da758],al            ; limit of speed

; ------ display of plane to new position

l5097:   call      l509b                    ; display of plane
         ret

l500d    ENDP

; -----------------------------------------------------------------------------
;    display of plane (itself with shadow)
; -----------------------------------------------------------------------------

l509b    PROC      NEAR

         test      byte ptr ds:[da769],2    ; displayed ground ?
         jnz       l50a8                    ; not displayed ground
         call      l50c2                    ; preparation to display of shadow
         call      l5232                    ; display of shadow
l50a8:   call      l50d3                    ; preparation to display of plane
         call      l5232                    ; display of plane
         ret

l509b    ENDP

; -----------------------------------------------------------------------------
;        erase of plane (itself with shadow)
; -----------------------------------------------------------------------------

l50af    PROC      NEAR

         test      byte ptr ds:[da769],2    ; displayed ground ?
         jnz       l50bc                    ; not displayed ground
         call      l50c2                    ; preparation to erase of shadow of plane
         call      l5287                    ; erase of shadow
l50bc:   call      l50d3                    ; preparation to erase of plane
         call      l5287                    ; erase of plane
                                            ; (here missing Ret !)

l50af    ENDP

; -----------------------------------------------------------------------------
;    preparation to display/erase of shadow of plane
; -----------------------------------------------------------------------------

l50c2    PROC      NEAR

         mov       al,3                     ; picture - shadow of plane
         mov       ds:[da732],al            ; number of picture to display
         mov       al,ds:[da759]            ; position of plane horizontally X
         mov       ds:[da733],al            ; position to display of shadow X
         mov       byte ptr ds:[da734],124  ; number lines to display of shadow Y
         ret

l50c2    ENDP

; -----------------------------------------------------------------------------
;    preparation to display of plane
; -----------------------------------------------------------------------------

l50d3    PROC      NEAR

         mov       al,ds:[da740]            ; phase display of plane (slope)
         mov       ds:[da732],al            ; number of picture to display
         mov       al,ds:[da759]            ; position of plane horizontally X
         mov       ds:[da733],al            ; position to display of plane
         mov       al,ds:[da75a]            ; position of plane vertically Y
         mov       ds:[da734],al            ; number lines to display of plane
         ret

l50d3    ENDP

; -----------------------------------------------------------------------------
;    intro display of scene (background)
; -----------------------------------------------------------------------------
;þ
l50e6    PROC      NEAR

; ------ display of sky in background (56 of lines)

         mov       si,0                     ; pointer of numbers lines
         mov       ax,5555h                 ; blue-green color
l50ec:   mov       bx,ds:[si+da4b0]         ; address of videoline
         mov       cx,40                    ; length of videoline (of words)
l50f3:   mov       es:[bx],ax               ; save colors
         inc       bx
         inc       bx
         loop      l50f3                    ; next word to of row
         inc       si
         inc       si                       ; pointer of numbers lines
         cmp       si,OBZOR*2               ; is last line ?
         jne       l50ec                    ; next line

; ------ display gets worse in background (10 of lines)

         mov       si,45*2                  ; initial line * 2
         mov       di,0                     ; pointer in of picture
l5107:   mov       bx,ds:[si+da4b0]         ; address of videoline
         mov       cx,80                    ; number of byte to of line
l510e:   mov       al,ds:[di+da0e8]         ; picture gets worse in further
         mov       es:[bx],al               ; save of byte
         inc       di
         inc       bx
         loop      l510e                    ; next byte to of row
         inc       si
         inc       si
         cmp       si,55*2
         jne       l5107                    ; next line of picture

; ------ test, whether itself displays factory in further (except first section)

         mov       al,ds:[da76b]            ; number of scene
         and       al,0fch                  ; number section (without of numbers subscene)
         jz        l5172                    ; is first section - not factory

; ------ of determination addresses of picture of factory

         mov       di,4                     ; offset addresses for scene 12 and more
         cmp       al,12                    ; is scene 12 ?
         jnc       l5137                    ; is scene 12 or more
         mov       ah,0                     ; AX = number of scene
         shr       ax,1                     ; number of scene / 2
         sub       ax,2                     ; (number of scene-1) / 2
         mov       di,ax                    ; offset addresses 0 or 2

; ------ transfer definition of picture of factory to working of table of pointers

l5137:   mov       si,0                     ; pointer in working in table param.
         mov       cx,4                     ; number of parameter to of transfer
l513d:   mov       ax,word ptr ds:[di+d0000] ; parameter to of transfer
         mov       word ptr ds:[si+da716],ax ; save of parameter
         add       si,2                     ; offset to storing of parameter
         add       di,6                     ; address next of parameter
         loop      l513d                    ; transfer next of parameter

; ------ display of factory

         mov       si,word ptr ds:[da716]   ; initial number of videoline
         mov       di,word ptr ds:[da718]   ; address of picture
l5155:   mov       bx,ds:[si+da4b0]         ; address of videoline
         add       bx,word ptr ds:[da71a]   ; initial position of picture
         mov       cx,ds:[da71c]            ; width of picture (of byte to of line)
l5161:   mov       al,ds:[di]               ; byte to display
         mov       es:[bx],al               ; save to of video memory
         inc       di
         inc       bx
         loop      l5161                    ; next byte to in line
         add       si,2                     ; increase of pointer of videolines
         cmp       si,55*2                  ; last line ?
         jne       l5155                    ; not last line

l5172:   ret

l50e6    ENDP

; -----------------------------------------------------------------------------
;    building of table of addresses of videolines
; -----------------------------------------------------------------------------

l5173    PROC      NEAR

         mov       cx,200                   ; number of videolines
         mov       si,0                     ; pointer in table of lines
l5179:   mov       ax,si                    ; number lines * 2
         shr       ax,1                     ; number lines
         shr       ax,1                     ; line / 2
         imul      byte ptr ds:[da714]      ; address lines/2
         test      si,2                     ; is it even line ?
         jz        l518c
         add       ax,2000h                 ; correction addresses lines
l518c:   mov       ds:[si+da4b0],ax         ; save addresses lines
         inc       si
         inc       si                       ; increase of pointer in table
         loop      l5179                    ; next line
         ret

l5173    ENDP

; -----------------------------------------------------------------------------
;    handling of shift ground
; -----------------------------------------------------------------------------

l5195    PROC      NEAR

; ------ test, whether itself ground displays

         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l519d                    ; is displayed
         ret

; ------ of determination colors lines ground according to of numbers of scene

l519d:   mov       bl,ds:[da76b]            ; number of scene (0 until 19)
         mov       bh,0
         shr       bx,1
         shr       bx,1                     ; scene / 4
         db        81h,0e3h,3,0
;         and BX,3
         mov       al,ds:[bx+d0024]         ; table of colors of lines
         mov       ds:[d0028],al            ; current color of lines

; ------ address in table of lines previous phase

         mov       ah,0
         mov       al,ds:[da753]            ; previous phase in table
         shl       al,1
         shl       al,1
         shl       al,1
         mov       si,ax                    ; offset in table of lines

; ------ shift relative of pointer elapsed of distance

         mov       ah,0
         mov       al,ds:[da758]            ; speed of flight
         mov       dh,0
         mov       dl,ds:[da754]            ; relative flown away distance
         add       ax,dx                    ; shift background
         mov       ds:[da754],al            ; phase

; ------ calculation new phase in table of addresses of lines

         mov       cl,5                     ; number by rotation
         shr       ax,cl
         shr       dx,cl
         sub       al,dl                    ;
         add       al,ds:[da753]            ; + old phase
         cmp       al,13
         jb        l51e1
         sub       al,13                    ; fix phase
l51e1:   mov       ah,0
         mov       ds:[da753],al

; ------ new address in table of lines

         shl       al,1
         shl       al,1
         shl       al,1
         mov       di,ax                    ; address new of lines
         mov       cx,8                     ; number of lines to display

; ------ erase old lines

l51f1:   mov       al,ds:[si+da408]         ; number old lines
         cmp       al,0ffh
         je        l5203                    ; invalid line
         add       al,OBZOR                 ; + initial line ground
         call      l521b                    ; address of videoline AL
         mov       al,0                     ; black color
         call      l5226                    ; erase of videoline with byte AL

; ------ display new lines

l5203:   mov       al,ds:[di+da408]         ; number new lines
         cmp       al,0ffh                  ; displays itself line ?
         je        l5216                    ; line itself do not display
         add       al,OBZOR                 ; + initial line ground
         call      l521b                    ; address of videoline AL
         mov       al,ds:[d0028]            ; color to display of videoline
         call      l5226                    ; erase of videoline with byte AL

; ------ preparation for next of line

l5216:   inc       di                       ; pointer new lines
         inc       si                       ; pointer old lines
         loop      l51f1
         ret

l5195    ENDP

; -----------------------------------------------------------------------------
;    address of videoline AL
; -----------------------------------------------------------------------------

l521b    PROC      NEAR

         mov       bh,0
         mov       bl,al                    ; number of videoline
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address of videoline
         ret

l521b    ENDP

; -----------------------------------------------------------------------------
;    erase of videoline ground with byte AL
; -----------------------------------------------------------------------------

l5226    PROC      NEAR

         push      cx
         mov       cx,80                    ; length of videoline
l522a:   mov       es:[bx],al               ; erase of byte
         inc       bx
         loop      l522a                    ; next byte
         pop       cx
         ret

l5226    ENDP

; -----------------------------------------------------------------------------
;    display of picture
; -----------------------------------------------------------------------------

l5232    PROC      NEAR

; ------ preparation to display of picture

         call      l52d5                    ; preparation to display/erase picture.
         jc        l5238                    ; picture itself displays OK
         ret

; ------ preparation to display of one lines of picture

l5238:   mov       bh,0
         mov       bl,ds:[da718]            ; pointer lines to display
         add       bl,OBZOR                 ; + initial line of horizon
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address lines in of video memory
         mov       byte ptr ds:[da71b],0    ; correction position to word
         add       bx,word ptr ds:[da71a]   ; reading initial position of picture
         mov       si,ds:[da72a]            ; address masks of picture
         mov       di,ds:[da72c]            ; address of picture to display

; ------ display of one lines of picture

         mov       ch,0
         mov       cl,ds:[da72f]            ; limited width of picture (of byte)
l525e:   mov       al,es:[bx]               ; original byte from of screen
         and       al,ds:[si]               ; masking with mask of picture
         or        al,ds:[di]               ; adding of picture
         mov       es:[bx],al               ; save new of picture
         inc       bx                       ; pointer addresses of video memory
         inc       si                       ; pointer masks of picture
         inc       di                       ; pointer of picture
         loop      l525e                    ; next byte to in line

; ------ preparation to display next lines

         dec       byte ptr ds:[da731]      ; counter of lines to display
         jz        l5286                    ; end
         mov       ah,0
         mov       al,ds:[da726]            ; width of whole of picture (of byte)
         add       ds:[da72a],ax            ; increase addresses masks of picture
         add       ds:[da72c],ax            ; increase addresses of picture
         inc       byte ptr ds:[da718]      ; increase of numbers lines
         jmp       short l5238              ; display next lines
l5286:   ret

l5232    ENDP

; -----------------------------------------------------------------------------
;        erase of picture
; -----------------------------------------------------------------------------

l5287    PROC      NEAR

; ------ preparation to erase of picture

         call      l52d5                    ; preparation to display/erase picture.
         jc        l528d                    ; picture itself erases OK
         ret

; ------ preparation to erase of one lines of picture

l528d:   mov       bh,0
         mov       bl,ds:[da718]            ; pointer lines to erase
         add       bl,OBZOR                 ; + initial line of horizon
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address lines in of video memory
         mov       byte ptr ds:[da71b],0    ; correction position to word
         add       bx,word ptr ds:[da71a]   ; reading initial position of picture
         mov       si,ds:[da72a]            ; address masks displayed of picture

; ------ erase of one lines of picture

         mov       ch,0
         mov       cl,ds:[da72f]            ; limited width of picture (of byte)
l52af:   mov       al,es:[bx]               ; original byte from of screen
         and       al,ds:[si]               ; masking of picture with mask
         mov       es:[bx],al               ; save new of byte
         inc       bx                       ; pointer in of video memory
         inc       si                       ; pointer masks of picture
         loop      l52af                    ; next byte to in line

; ------ preparation to erase next lines

         dec       byte ptr ds:[da731]      ; counter of lines to erase
         jz        l52d4                    ; end
         mov       ah,0
         mov       al,ds:[da726]            ; width of whole of picture (of byte)
         add       ds:[da72a],ax            ; increase addresses masks of picture
         add       ds:[da72c],ax            ; increase addresses of picture
         inc       byte ptr ds:[da718]      ; increase of numbers lines
         jmp       l528d                    ; erase next lines
l52d4:   ret

l5287    ENDP

; -----------------------------------------------------------------------------
;    preparation to display/erase of picture
; -----------------------------------------------------------------------------

l52d5    PROC      NEAR

; ------ control coordinates

         cmp       byte ptr ds:[da734],144  ; max. number lines of picture 144
         jae       l52e3                    ; big number lines
         cmp       byte ptr ds:[da733],208  ; max. position 208
         jb        l52e5                    ; position OK
l52e3:   clc                                ; flag - do not display itself
         ret

; ------ offset in table of definitions of picture

l52e5:   mov       al,ds:[da732]            ; number of picture
         mov       ah,0
         shl       ax,1
         shl       ax,1
         shl       ax,1                     ; number of picture * 8
         mov       bx,ax                    ; offset in table of definitions of picture

; ------ dimensions of picture

         mov       al,byte ptr ds:[bx+d0030]; height of picture
         mov       ds:[da721],al            ; height of picture (of lines)
         mov       al,byte ptr ds:[bx+d0030+1] ; width of picture
         mov       ds:[da722],al            ; width of picture (of byte)

; ------ offset addresses of picture (even or odd initial position)

         test      byte ptr ds:[da733],1    ; is odd position ?
         jz        l530e                    ; is even position
         mov       ax,ds:[bx+d0030+4]       ; address for odd position
         jmp       short l5312
         nop
l530e:   mov       ax,ds:[bx+d0030+2]       ; address for even position

; ------ address of picture to display

l5312:   mov       dx,offset d0300          ; table of picture
         add       dx,ax
         mov       ds:[da72c],dx            ; address displayed of picture

; ------ address masks of picture to display

         mov       dx,offset d51f4          ; table of masks
         add       dx,ax
         mov       ds:[da72a],dx            ; address masks displayed of picture

; ------ pointer of numbers lines to display of picture

         mov       al,ds:[da734]            ; number lines to display of picture
         mov       ds:[da718],al            ; pointer of numbers lines to display

; ------ position to display of picture

         mov       al,ds:[da733]            ; position to display of picture
         shr       al,1                     ; conversion coordinates to bytes
         mov       word ptr ds:[da71a],ax   ; offset of start displayed of picture

; ------ number of lines to display of picture

         mov       al,ds:[da721]            ; height of picture
         mov       ds:[da731],al            ; counter of lines to display of picture

; ------ of limit number of lines, is-LI picture too much low

         add       al,ds:[da734]             ; number last lines of picture
         clc
         sbb       al,144                   ; maximal line
         jc        l5345                    ; number lines is OK
         sub       ds:[da731],al            ; at overflow of limit of size

; ------ width of picture to display (number of byte)

l5345:   mov       al,ds:[da722]            ; width of picture (in bytes)
         mov       ds:[da726],al            ; width of picture to display
         mov       ds:[da72f],al            ; limited width of picture to display

; ------ of limit of width of picture, is-LI too much right

         mov       al,ds:[da71a]            ; offset of start displayed of picture
         add       al,ds:[da722]            ; calculation of last of byte of picture
         mov       ds:[da722],al            ; last byte of picture
         cmp       al,104                   ; maximal position of picture
         jb        l5362                    ; width of picture is OK
         sub       al,104                   ; overflow of width of picture
         sub       ds:[da72f],al            ; decrease of width of picture
l5362:   mov       byte ptr ds:[da72f+1],0

; ------ control, whether is picture too much left

         cmp       byte ptr ds:[da71a],24   ; offset of start displayed of picture
         jnc       l5392                    ; picture not too much left
         cmp       byte ptr ds:[da722],25   ; is end too much left ?
         jae       l5377                    ; not too much left
         clc                                ; flag - do not display itself
         ret

; ------ fix of start of picture

l5377:   mov       al,24
         sub       al,ds:[da71a]            ; offset of start shows. of picture
         mov       ah,0
         add       ds:[da72a],ax            ; address masks displayed of picture
         add       ds:[da72c],ax            ; address displayed of picture
         sub       ds:[da72f],al            ; width of cut displayed of picture
         mov       byte ptr ds:[da71a],0    ; offset of start displayed of picture
         stc                                ; flag - displays itself
         ret

l5392:   sub       byte ptr ds:[da71a],24   ; fix position of start
         stc                                ; flag - displays itself
         ret

l52d5    ENDP

; -----------------------------------------------------------------------------
;        (forgotten procedure - has it to be input from keyboard)
; -----------------------------------------------------------------------------

l5399    PROC      NEAR

         sti
l539a:   mov       ah,1
         int       16
         jz        l53a7
         mov       ax,0
         int       16
         jmp       short l539a
l53a7:   ret

l5399    ENDP

         db        8 dup(0)

; -----------------------------------------------------------------------------
;    generation new stars (4. subscene)
; -----------------------------------------------------------------------------

l53b0    PROC      NEAR

; ------ test, whether are stars handled

         test      byte ptr ds:[da769],2    ; displayed ground ?
         jnz       l53b8                    ; not displayed ground
l53b7:   ret

l53b8:   inc       byte ptr ds:[da74a]      ; counter of handling stars
         test      byte ptr ds:[da74a],1
         jz        l53b7

; ------ basing definition new stars

         mov       di,9                     ; number of object = star
         call      l5f14                    ; insert of object to of table of object
         jc        l53b7                    ; table is full

; ------ coordinates X stars

         call      l6160                    ; generator of random of numbers
         and       al,7fh                   ; position 0 until 127
         add       al,40h                   ; + start 64 = position 64 until 191
         mov       ds:[si+da688+1],al         ; position of object X

; ------ generation of numbers of movement stars

l53d6:   call      l6160                    ; generator of random of numbers (byte)
         and       al,7                     ; number 0 until 7
         cmp       al,5                     ; is number OK ?
         ja        l53d6                    ; is big number - again
                                            ;   here is number 0 until 5
         add       al,19                    ; + start = 19 until 24 (=right)
         test      byte ptr ds:[si+da688+1],80h ; is left part ?
         jnz       l53ea                    ; is right part
         add       al,6                     ; correction left = 25 until 30 (=left)

l53ea:   call      l614a                    ; insertion of object to of table of movement
         mov       byte ptr ds:[si+da688+2],54 ; coordinates objects Y (line)
         mov       byte ptr ds:[si+da688+5],38h
         ret

l53b0    ENDP

; -----------------------------------------------------------------------------
;    generation space of ship and bombs
; -----------------------------------------------------------------------------

l53f8    PROC      NEAR

; ------ test, whether is requested generation space of ship

         test      byte ptr ds:[da769],4    ; is possible to generate ship ?
         jnz       l5400                    ; not requested generation of ship
l53ff:   ret

l5400:   cmp       byte ptr ds:[da763],1    ; number of remaining of gates to passing
         jne       l53ff
         and       byte ptr ds:[da769],0f7h ; cancel of request generation of ship

; ------ finding space of ship in table

         mov       si,0                     ; start of table
         mov       cx,10h                   ; number of items in table
l5412:   cmp       byte ptr ds:[si+da688],6 ; type of object = space ship ?
         je        l5459                    ; found space ship
         add       si,8
         loop      l5412

; ------ generation space of ship

         mov       di,6                     ; space ship
         call      l5f14                    ; insert of object to of table of object
         jc        l53ff                    ; not free place in table

; ------ generation of movement space of ship

         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l5450                    ; is displayed
         call      l6160                    ; generator of random of numbers
         test      al,80h
         jnz       l5439
         mov       al,16
         jmp       short l543b
         nop

l5439:   mov       al,15
l543b:   call      l614a                    ; insertion of object to of table of action

; ------ parameters of pointer of object

         mov       byte ptr ds:[si+da688+1],80h ; position of object X
         mov       byte ptr ds:[si+da688+2],90h ; line of object Y
         mov       al,ds:[da762]
         mov       ds:[si+da688+5],al
         ret

; ------ generation of movement space of ship, is-LI displayed ground

l5450:   call      l6160                    ; generator of random of numbers
         and       al,3                     ; number 0 until 3
         add       al,3                     ; number 3 until 6
         jmp       short l543b

; ------

l5459:   test      byte ptr ds:[si+da688+7],10h
         jnz       l5461
l5460:   ret

; ------ counter for generation bombs

l5461:   cmp       byte ptr ds:[da749],0    ; is already possible to generate bombs ?
         jz        l546d                    ; is already possible
         dec       byte ptr ds:[da749]      ; counter generation bombs
         ret

l546d:   mov       ax,si                    ; offset definition space of ship
         mov       ds:[da721],al            ; storage of offset definition
         mov       al,ds:[da768]            ; speed generation bombs of ship
         mov       ds:[da749],al            ; counter for generation bombs of ship

; ------ generation of pointer bombs

         cmp       byte ptr ds:[si+da688+3],2 ; size of object
         jb        l5460                    ; small size
         mov       di,4                     ; object = bomb
         call      l5f14                    ; insert of object to of table of object
         jc        l5460

         mov       al,12
         call      l614a                    ; insertion of object to of table of action

; ------ copy of parameter space of ship to of parameter bombs (coordinates, ...)

         mov       bl,ds:[da721]            ; offset definition space of ship
         mov       bh,0
         mov       al,ds:[bx+da688+3]         ; size space of ship
         mov       ds:[si+da688+3],al         ; size of object
         mov       bl,al                    ; size of object
         mov       al,ds:[bx+da776]
         mov       bl,ds:[da721]            ; offset definition space of ship
         add       al,ds:[bx+da688+1]         ; position space of ship X
         mov       ds:[si+da688+1],al         ; position bombs X
         mov       al,ds:[bx+da688+2]         ; coordinates space of ship Y
         mov       ds:[si+da688+2],al         ; coordinates bombs Y
         mov       byte ptr ds:[si+da688+5],20h
         mov       al,3
         call      l680e                    ; sound indication generation bombs
         ret

l53f8    ENDP

; -----------------------------------------------------------------------------
;    generation bombs of big UFO
; -----------------------------------------------------------------------------

l54bf    PROC      NEAR

         test      byte ptr ds:[da769],80h  ; request to generate bombs UFO ?
         jz        l54d1
         cmp       byte ptr ds:[da747],0    ; counter of delay for generation bombs
         je        l54d2                    ; is possible generation
         dec       byte ptr ds:[da747]      ; counter of delay for generation bombs
l54d1:   ret

; ------ finding of object - big UFO

l54d2:   mov       si,10h
l54d5:   cmp       byte ptr ds:[si+da688],3 ; type of object = big UFO
         jz        l54e8                    ; found big UFO
l54dc:   add       si,8
         cmp       si,80h
         jne       l54d5
         jmp       short l5533              ; end - UFO not found
         nop

; ------ test, whether satisfies position

l54e8:   cmp       byte ptr ds:[si+da688+1],28h ; min. position of object 40 ?
         jb        l54dc                    ; too much left
         cmp       byte ptr ds:[si+da688+1],0d7h ; max. position 215 ?
         jnc       l54dc                    ; too much right

; ------ generation definition bombs of big UFO

         mov       ax,si
         mov       ds:[da735],al            ; storage of offset definition UFO
         mov       di,4                     ; object = bomb
         call      l5f14                    ; insert of object to of table of object
         jc        l54d1

         mov       al,12
         call      l614a                    ; insertion of object to of table of action

; ------ generation of parameter bombs from of parameter UFO

         mov       al,ds:[da735]            ; offset definition UFO
         mov       ah,0
         mov       di,ax
         mov       al,ds:[di+da688+1]         ; position of object X
         add       al,4
         mov       ds:[si+da688+1],al         ; position of object X
         mov       al,ds:[di+da688+2]         ; coordinates of object Y
         mov       ds:[si+da688+2],al         ; coordinates of object Y
         mov       al,ds:[di+da688+3]         ; size of object
         mov       ds:[si+da688+3],al         ; size of object
         mov       byte ptr ds:[si+da688+5],80h
         mov       al,3
         call      l680e                    ; sound signalizing

l5533:   mov       al,ds:[da766]            ; speed generation bombs UFO
         mov       ds:[da747],al            ; counter for generation next bombs
         ret

l54bf    ENDP

; -----------------------------------------------------------------------------
;    generation bombs gates
; -----------------------------------------------------------------------------

l553a    PROC      NEAR

; ------ test, whether has to be generated bomb gates

         test      byte ptr ds:[da769],60h  ; request generation bombs gates
         jz        l554c
         cmp       byte ptr ds:[da748],0    ; counter generation bombs gates
         je        l554d
         dec       byte ptr ds:[da748]
l554c:   ret

; ------ finding definition gates

l554d:   mov       si,10h
l5550:   cmp       byte ptr ds:[si+da688],1 ; object = column
         je        l5567                    ; is gate (column)
l5557:   add       si,8
         cmp       si,80h
         jne       l5550
l5560:   mov       al,ds:[da767]            ; speed generation bombs gates
         mov       ds:[da748],al            ; counter for generated next bombs
         ret

; ------ test, whether is gate far

l5567:   mov       ax,si
         mov       ds:[da735],al            ; storage of offset definition gates
         cmp       byte ptr ds:[si+da688+3],7 ; size of object
         jnc       l5557                    ; is too much far gate

; ------ generation of movement bombs

         call      l6160                    ; generator of random of numbers
         shr       al,1                     ;
         jnc       l55d4

         test      byte ptr ds:[da769],20h
         jz        l5557
         test      byte ptr ds:[si+da688+7],8
         jnz       l558d
l5588:   mov       al,0eh
         jmp       short l558f
         nop
l558d:   mov       al,0dh
l558f:   mov       ds:[da734],al            ; number lines to display of picture

; ------ generation bombs from gates

         mov       di,8                     ; bomb gates
         call      l5f14                    ; insert of object to of table of object
         jc        l5560

; ------ generation of parameter bombs according to of parameter gates

         mov       al,ds:[da734]            ; number lines to display of picture
         call      l614a                    ; insertion of object to of table of action
         mov       al,ds:[da735]            ; offset definition gates
         mov       ah,0
         mov       di,ax
         mov       al,ds:[di+da688+1]         ; position of object X
         mov       ds:[si+da688+1],al         ; position of object X
         mov       al,ds:[di+da688+2]         ; coordinates of object Y
         add       al,10h
         mov       ds:[si+da688+2],al         ; coordinates of object Y
         mov       al,ds:[di+da688+3]         ; size of object
         mov       ds:[si+da688+3],al         ; size of object
         mov       byte ptr ds:[si+da688+5],80h
         mov       al,4
         call      l680e                    ; sound signalizing
         mov       al,ds:[da735]            ; offset definition gates
         mov       ah,0
         mov       si,ax
         jmp       short l5557              ; next object

l55d4:   test      byte ptr ds:[da769],40h
         jnz       l55de
         jmp       l5557                    ; next object
l55de:   test      byte ptr ds:[si+da688+7],8
         jnz       l5588
         jmp       short l558d

l553a    ENDP

; -----------------------------------------------------------------------------
;    generation of big UFO
; -----------------------------------------------------------------------------

l55e7    PROC      NEAR

; ------ test, whether has to be generated big UFO

         test      byte ptr ds:[da769],10h  ; enabled generation of big UFO ?
         jz        l55f9                    ; not enabled generation UFO
         cmp       byte ptr ds:[da744],0    ; counter of delay generation UFO
         je        l55fa                    ; is OK
         dec       byte ptr ds:[da744]      ; reading of delay UFO
l55f9:   ret

; ------ generation of big UFO

l55fa:   mov       di,3                     ; big UFO
         call      l5f14                    ; insert of object to of table of object
         jc        l55f9                    ; table of object full

; ------ generation of movement of big UFO

         call      l6160                    ; generator random
         and       al,0ah                   ; number of movement 0, 2, 8, 10
         call      l614a                    ; insertion of object to of table of action

; ------ parameters UFO

         mov       byte ptr ds:[si+da688+3],8 ; size of object (far)
         call      l6160                    ; generator random
         mov       ds:[si+da688+1],al       ; position of object X
         mov       al,ds:[da761]
         mov       ds:[si+da688+5],al

; ------ preparation for generation next UFO

         mov       al,ds:[da760]            ; speed generation UFO
         mov       ds:[da744],al            ; counter of delay before next UFO
         ret

l55e7    ENDP

; -----------------------------------------------------------------------------
;    initialization of program, waiting to of start of game
; -----------------------------------------------------------------------------

l5624    PROC      NEAR

; ------ of turning off of sound of generator

         in        al,[61h]
         and       al,0fch
         out       [61h],al                 ; turning off of sound of generator

; ------ of setting color palettes blue

         mov       al,30h
         mov       dx,3d9h                  ; register of palettes CGA
         out       dx,al                    ; setting of register of palettes CGA

; ------ erase of video memory

         call      l59fe                    ; erase of video memory

; ------ comparison, whether is achieved score higher than maximal score

         mov       cx,4                     ; length score
         mov       si,0                     ; pointer in table score
l5639:   mov       al,ds:[si+da772]         ; achieved score (8 digits BCD)
         cmp       al,ds:[si+da76e]         ; is higher than maximal score ?
         ja        l5648                    ; achieved score is higher
         jb        l5659                    ; achieved score is lower than maximum.
         inc       si                       ; increase of pointer in table
         loop      l5639                    ; next byte score

; ------ achieved score is higher than maximal - copy to of maximal score

l5648:   mov       cx,4                     ; length score
         mov       si,0                     ; pointer in table
l564e:   mov       al,ds:[si+da772]         ; achieved score (8 digits BCD)
         mov       ds:[si+da76e],al         ; copy to of maximal score
         inc       si                       ; increase of pointer
         loop      l564e                    ; next byte score

; ------ test, whether is some maximal score (whether already begins some game)

l5659:   mov       al,ds:[da76e]            ; maximal score - 1. byte
         or        al,ds:[da76f]            ; is achieved of some score ?
         or        al,ds:[da770]
         or        al,ds:[da771]
         jz        l5684                    ; not still none score

; ------ display of achieved and of maximal score (if some score is)

         mov       si,offset daa32          ; text "Score:"
         call      l5a61                    ; display of text DS:SI
         mov       di,offset da772          ; score in BCD of shape (8 BCD digits)
         inc       di                       ; without of lowest of row
         call      l5b39                    ; display of numbers BCD 6 digits
         mov       si,offset daa3b          ; text "HIGH:"
         call      l5a61                    ; display of text DS:SI
         mov       di,offset da76e          ; maximal score in BCD of shape
         inc       di                       ; without of lowest of row
         call      l5b39                    ; display of numbers BCD 6 digits

; ------ of initialization of register for to new game

l5684:   mov       byte ptr ds:[da76c],8    ; speed firing
         mov       byte ptr ds:[da76a],3    ; number of life
         mov       byte ptr ds:[da76b],0    ; number of scene (0 until 19)
         mov       word ptr ds:[da7d0],0ffh ;
         mov       byte ptr ds:[da772],0    ; achieved score - digits 6 and 7
         mov       byte ptr ds:[da773],0    ; achieved score - digits 4 and 5
         mov       byte ptr ds:[da774],0    ; achieved score - digits 2 and 3
         mov       byte ptr ds:[da775],0    ; achieved score - digits 0 and 1
         mov       byte ptr ds:[da746],0    ; score at in last adding of life
         mov       byte ptr ds:[da73e],10h  ; number of scene and subscene in BCD of shape
         mov       byte ptr ds:[da73f],0ffh ; 0FFh=displays itself intro of scene; 0=not

; ------ display of picture "Buck Rogers"

         mov       si,offset db1d0          ; title picture
         mov       dx,62                    ; number of lines of picture
         mov       di,20                    ; initial line (pointer of lines)
l56c5:   mov       cx,59                    ; number of byte to of line
         mov       bx,ds:[di+da4b0]         ; address lines
         add       bx,10                    ; shift lines to position
l56cf:   mov       al,ds:[si]               ; byte to display
         mov       es:[bx],al               ; save to of video memory
         inc       si                       ;
         inc       bx
         loop      l56cf                    ; next byte of picture
         inc       di
         inc       di                       ; shift of pointer in table
         dec       dx                       ; counter of lines to display
         jnz       l56c5                    ; display next lines

; ------ display of license of information "Copyright"

         mov       si,offset da9f6          ; text "Copyright"
         call      l5a61                    ; display of text DS:SI
         mov       si,offset daa07          ; license information
         call      l5a61                    ; display of text DS:SI

; ------ emptying of buffer keyboard

         sti
l56ea:   mov       ah,1
         int       16h                      ; test keys
         jz        l56f6                    ; not none key
         mov       ah,0
         int       16h                      ; cancel of character
         jmp       short l56ea              ; test next of character keys

; ------ synchronization to start of pulse of joystick And (for test, whether is joystick)

l56f6:   mov       dx,201h                  ; port of joystick
         cli                                ; prohibition of interrupt
         out       dx,al                    ; initialization of port
l56fb:   in        al,dx                    ; reading of state of joystick
         and       al,3                     ; coordinates
         cmp       al,3                     ; start of pulse of both coordinates ?
         je        l5710                    ; is start of pulse coordinates
         inc       byte ptr ds:[da8dc]      ; counter of passes of test of joystick
         jnz       l56fb                    ; not still Time-Out
         mov       byte ptr ds:[da8dd],1    ; flag, that not joystick
         jmp       short l5727
         nop

; ------ measurement of period of pulse of joystick And

l5710:   mov       cx,10000                 ; maximal period for measurement
l5713:   in        al,dx                    ; reading of state of port of joystick
         test      al,3                     ; end of pulse 1 of both coordinates ?
         jz        l5722                    ; end of pulse 1 of both coordinates
         loop      l5713                    ; next measurement of period
         mov       byte ptr ds:[da8dd],1    ; flag, that not joystick
         jmp       short l5727              ;
         nop
l5722:   mov       byte ptr ds:[da8dd],0    ; flag, that is joystick

; ------ of initialization of table stars

l5727:   sti                                ; interrupt again enabled
         mov       word ptr ds:[da7ce],0    ; pointer in table password
l572e:   mov       di,0                     ; pointer in table of addresses stars
         mov       si,0                     ; pointer in table of definitions stars
         mov       cx,20h                   ; number stars
l5737:   call      l58ea                    ; initialization of one stars
         mov       word ptr ds:[di+da780],2028h ; address old stars - outside
         add       si,8                     ; shift addresses in table stars
         inc       di                       ; shift addresses in table of addresses
         inc       di
         loop      l5737                    ; next star

; ------ waiting to press buttons of joystick (strange - is it nonfunctional)

         mov       si,0
l574a:   cmp       byte ptr ds:[da8dd],0    ; is joystick ?
         jmp       short l5764              ; not (has to be approximately Is)

         mov       dx,201h                  ; port of joystick
         out       dx,al                    ; initialization of joystick
         in        al,dx                    ; reading of state of joystick
         and       al,30h                   ; reading of buttons of joystick And
         cmp       al,30h                   ; are buttons And enabled ?
         je        l5764                    ; are enabled
         mov       byte ptr ds:[da75b],1    ; flag of control by joystick
         jmp       l591f                    ; initialization new of scene

l5764:   mov       byte ptr ds:[da8dc],1    ; counter of passes of test of joystick

; ------ test, whether was pressed key, cancel of buffer keyboard

         cli
         push      ds
         mov       ax,40h
         mov       ds,ax
         mov       bx,ds:[1ah]              ; reading address from of buffer keyboard
         cmp       bx,ds:[1ch]              ; is something in of buffer ?
         mov       byte ptr ds:[1ch],1eh    ; cancel content of buffer
         mov       byte ptr ds:[1ah],1eh    ; cancel content of buffer
         sti
         je        l57ef                    ; not nothing in of buffer keyboard

; ------ input of character from keyboard

         call      l4ed6                    ; input of character from keyboard+of interrupt
         and       ax,0ffdfh                ; character - of conversion to big letter
         pop       ds                       ; return DS
         mov       byte ptr ds:[da75b],0    ; flag of control keyboard

; ------ test, whether is pressed key password

         mov       di,ds:[da7ce]            ; pointer in table password
         cmp       ax,ds:[di+da7c4]         ; is it key password ?
         jne       l57ec                    ; not password - START of game
         inc       di
         inc       di
         mov       ds:[da7ce],di            ; pointer in table password
         cmp       di,10                    ; is already whole password ?
         jne       l57f0                    ; not still whole password

; ------ erase of all stars

         mov       dl,0                     ; byte to erase stars
         mov       di,0                     ; offset in table
         mov       cx,20h                   ; number stars in table
l57ae:   mov       bx,ds:[di+da780]         ; old address stars
         mov       es:[bx],dl               ; erase old stars
         inc       di
         inc       di
         loop      l57ae                    ; next star

; ------ display of picture of entry password (shape)

         mov       di,offset dc1e0          ; picture of entry password
         mov       word ptr ds:[da7ce],0bah ; pointer in table password
         mov       dx,41                    ; number of lines of picture
l57c5:   mov       bx,ds:[da7ce]            ; pointer of numbers of lines of picture
         mov       bx,ds:[bx+da4b0]         ; conversion to address in of video memory
         add       bx,37                    ; initial position of picture
         mov       cx,10                    ; number of byte to of line
l57d3:   mov       al,ds:[di]               ; byte to display
         mov       es:[bx],al               ; display of byte
         inc       di
         inc       bx
         loop      l57d3                    ; next byte to in line
         dec       dx                       ; counter of lines
         jnz       l57e2                    ; next line
         jmp       l572e                    ; continuation in handling stars

l57e2:   inc       word ptr ds:[da7ce]      ; increase of numbers lines of picture
         inc       word ptr ds:[da7ce]      ; increase of numbers lines of picture
         jmp       short l57c5              ; next line

l57ec:   jmp       l591f                    ; initialization new of scene

; ------ increment coordinates stars in of direction X

l57ef:   pop       ds
l57f0:   mov       byte ptr ds:[da8da],0    ; cancel of flag changes position
         mov       al,ds:[si+da7d6+3]       ; increment of fraction position X
         add       ds:[si+da7d6+5],al       ; increase of fraction position X
         jnc       l583e                    ; not change position X
         mov       byte ptr ds:[da8da],1    ; 1=flag changes position stars
         mov       cl,4
         shr       al,cl
         and       al,0eh
         jnz       l580e
         mov       al,2
l580e:   add       al,ds:[si+da7d6+3]       ; increase of fraction coordinates X
         jc        l5818
         mov       ds:[si+da7d6+3],al       ; new fraction X

; ------ of resolution, whether is shift left or right

l5818:   test      byte ptr ds:[si+da7d6+3],1 ; is direction right ?
         jz        l5830                    ; is direction right

; ------ of decrease coordinates stars X by direction left

         cmp       byte ptr ds:[si+da7d6],0 ; is already left edge ?
         jnz       l5829                    ; not still left edge
         jmp       l58e5                    ; generation new stars
l5829:   dec       byte ptr ds:[si+da7d6]   ; decrease position X
         jmp       short l583e
         nop

; ------ increase coordinates stars X by direction right

l5830:   cmp       byte ptr ds:[si+da7d6],79 ; is exceeded right edge ?
         jne       l583a                    ; not still exceeded
         jmp       l58e5                    ; generation new stars
l583a:   inc       byte ptr ds:[si+da7d6]   ; increase position X

; ------ increment coordinates stars in of measurement Y

l583e:   mov       al,ds:[si+da7d6+4]       ; fractional increment
         add       ds:[si+da7d6+6],al       ; increase of fraction
         jnc       l5881                    ; not change coordinates Y
         mov       byte ptr ds:[da8da],1    ; 1=flag changes position stars
         mov       cl,4
         shr       al,cl
         and       al,0eh
         jnz       l5857
         mov       al,2
l5857:   add       al,ds:[si+da7d6+4]
         jc        l5861
         mov       ds:[si+da7d6+4],al

; ------ of resolution, whether is direction of movement up or down

l5861:   test      byte ptr ds:[si+da7d6+4],1 ; is direction down ?
         jz        l5876                    ; is direction down

; ------ increase coordinates stars Y by direction up

         cmp       byte ptr ds:[si+da7d6+2],0 ; is already top edge ?
         jz        l58e5                    ; is top edge - next star
         dec       byte ptr ds:[si+da7d6+2] ; decrease coordinates stars Y
         jmp       short l5881
         nop

; ------ increase coordinates stars Y by direction down

l5876:   cmp       byte ptr ds:[si+da7d6+2],99 ; is already bottom edge ?
         jz        l58e5                    ; end - new star
         inc       byte ptr ds:[si+da7d6+2] ; increase coordinates stars Y

; ------ test, whether was change position stars (=whether itself star has to display)

l5881:   cmp       byte ptr ds:[da8da],0    ; was change position stars ?
         jz        l58db                    ; was not change position stars

; ------ address to display stars

         mov       bl,ds:[si+da7d6+2]       ; number of videoline Y stars / 2
         mov       bh,0
         shl       bx,1                     ; number of videoline * 2
         shl       bx,1                     ; number lines * 4
         mov       bx,ds:[bx+da4b0]         ; address lines in of video memory
         mov       al,ds:[si+da7d6]         ; position stars X
         mov       ah,0
         add       bx,ax                    ; address to display stars

; ------ test, whether is to new position black background (= whether itself displays)

         mov       dl,es:[bx]               ; original content of display
         cmp       dl,0                     ; is background (= black color) ?
         jne       l58cf                    ; is some picture - do not display itself

; ------ color stars

         mov       dl,ds:[si+da7d6+3]       ; picture stars
         and       dl,3                     ; mask of last of point
         cmp       dl,0                     ; was last point in of byte ?
         jz        l58b4                    ; was last point
         mov       dl,3                     ; white color

; ------ display stars to new position, preparation to cancel old position

l58b4:   mov       es:[bx],dl               ; display stars
         mov       di,si                    ; pointer in table stars
         shr       di,1
         shr       di,1
         mov       ax,ds:[di+da780]         ; address old stars
         mov       ds:[di+da780],bx         ; storage addresses new stars

; ------ erase old stars

l58c5:   mov       bx,ax                    ; address in of video memory
         mov       dl,0                     ; black color
         mov       es:[bx],dl               ; erase old stars
         jmp       short l58db
         nop

; ------ preparation to erase old position stars

l58cf:   mov       di,si                    ; pointer in table stars
         shr       di,1
         shr       di,1
         mov       ax,ds:[di+da780]         ; address old stars
         jmp       short l58c5

; ------ handling next stars

l58db:   add       si,8                     ; increase of pointer in table stars
         and       si,0ffh                  ; alignment (in total 20h stars)
         jmp       l574a                    ; handling next stars

; ------ generation new stars

l58e5:   call      l58ea                    ; generation new stars
         jmp       short l58db              ; handling next stars

l5624    ENDP

; -----------------------------------------------------------------------------
;        generation of one stars
; -----------------------------------------------------------------------------

l58ea    PROC      NEAR

; ------ initial row and position stars

         mov       byte ptr ds:[si+da7d6],40 ; position stars X
         mov       byte ptr ds:[si+da7d6+1],0
         mov       byte ptr ds:[si+da7d6+2],50 ; position stars Y (=line/2)

; ------ increment of fraction position X

         call      l6160                    ; generator random
         and       al,3fh                   ;
         or        al,6
         mov       ds:[si+da7d6+3],al       ; increment of fraction X

; ------ increment of fraction lines Y

         call      l6160                    ; generator random
         and       al,3fh
         or        al,6
         mov       ds:[si+da7d6+4],al       ; increment of fraction Y

; ------ fractions coordinates position stars

         mov       byte ptr ds:[si+da7d6+5],0 ; fraction coordinates X
         mov       byte ptr ds:[si+da7d6+6],0 ; fraction coordinates Y
         mov       byte ptr ds:[si+da7d6+7],0
         ret

l58ea    ENDP

; -----------------------------------------------------------------------------
;        START new of scene
; -----------------------------------------------------------------------------
;þ
l591f    PROC      NEAR

; ------ display of text about use keyboard/of joystick

         cmp       byte ptr ds:[da75b],0    ; handling keyboard ?
         jne       l592c                    ; not keyboard
         mov       si,offset daa54          ; text "using keyboard"
         jmp       short l592f
         nop
l592c:   mov       si,offset daa43          ; text "using joystick"
l592f:   call      l5a61                    ; display of text DS:SI

; ------ delay of display of text

         mov       cx,500                   ; length of delay
         mov       al,0
l5937:   inc       al
         jnz       l5937
         loop      l5937

; ------ calibration of joystick

         cmp       byte ptr ds:[da75b],0    ; is keyboard ?
         je        l5953                    ; is keyboard
         cmp       byte ptr ds:[da8db],0    ; is joystick calibrated ?
         jne       l5953                    ; was already calibrated
         call      l6850                    ; calibration of joystick
         mov       byte ptr ds:[da8db],1    ; flag calibration of joystick

; ------ of limit of numbers of scene

l5953:   cmp       byte ptr ds:[da76b],20   ; number of scene (at maximum 19)
         jb        l595f                    ; number of scene OK
         sub       byte ptr ds:[da76b],4    ; number of scene to last in section

; ------ of initialization definition of table of scene

l595f:   mov       al,14                    ; length of table of scene
         mul       byte ptr ds:[da76b]      ; number of scene -> offset in table
         add       ax,offset da8de          ; address definition of scene
         mov       di,0                     ; pointer in definition in table
         mov       si,ax                    ; address definition of scene
         mov       cl,14                    ; length definition of scene
         mov       ch,0
l5971:   mov       al,ds:[si]
         mov       ds:[di+da75c],al         ; save to definition of table
         inc       si
         inc       di
         loop      l5971                    ; next byte

; ------ new section - fuel to maximum

         mov       al,ds:[da76b]            ; number of scene
         and       al,3                     ; is first subscene ?
         jnz       l5991                    ; not new scene
         mov       byte ptr ds:[da74e],120  ; stock of fuel - byte 2
         mov       byte ptr ds:[da74c],0    ; stock of fuel - byte 0
         mov       byte ptr ds:[da74d],0    ; stock of fuel - byte 1

; ------ display of intro to scene and initial display of scene

l5991:   mov       byte ptr ds:[da73f],0ffh ; 0FFh=displays itself intro of scene; 0=not
         jmp       short l599e
         nop
l5999:   mov       byte ptr ds:[da73f],0    ; 0FFh=displays itself intro of scene; 0=not
l599e:   call      l59ed                    ; initial display of scene

; ------ of initialization positions of plane

         mov       byte ptr ds:[da75a],92   ; position of plane vertically Y
         mov       byte ptr ds:[da759],112  ; position of plane horizontally X

; ------ display number of life and display of pointer of fuel

         call      l62c0                    ; display number of life
         call      l4f94                    ; display of remaining of fuel

; ------ of initialization of pointers for to new scene (subscene)

         mov       al,30                    ; default speed
         mov       ds:[da758],al            ; speed of flight (30 until 120)
         mov       byte ptr ds:[da757],0
         mov       byte ptr ds:[da745],0
         mov       byte ptr ds:[da756],1
         mov       byte ptr ds:[da755],0    ; shift of base at of shift of rocket
         mov       byte ptr ds:[da754],0    ; new phase in table of lines
         mov       byte ptr ds:[da753],0    ; previous phase in table of lines
         mov       byte ptr ds:[da743],0

; ------ erase of table of object

         mov       si,0                     ; pointer in table of object
         mov       cx,8*MAXOBJ              ; length of table of object
l59df:   mov       byte ptr ds:[si+da688],0 ; cancel of object from of table
         inc       si
         loop      l59df                    ; next byte of table

; ------ display of total number of gates to passing

         call      l5db0                    ; display number of remaining of gates/of disk
         jmp       l4f27                    ; basic cycle of game

l591f    ENDP

; -----------------------------------------------------------------------------
;    display of intro to scene and initial display of scene
; -----------------------------------------------------------------------------

l59ed    PROC      NEAR

         call      l59fe                    ; erase of video memory
         call      l5a92                    ; display of intro to scene
         test      byte ptr ds:[da769],2    ; displayed ground ?
         jnz       l59fd                    ; not displayed ground
         call      l50e6                    ; display background of scene
l59fd:   ret

l59ed    ENDP

; -----------------------------------------------------------------------------
;    erase of video memory (erases 4000h of byte)
; -----------------------------------------------------------------------------

l59fe    PROC      NEAR

         mov       cx,2000h                 ; length of video memory (of words)
         mov       ax,0                     ; zeroing word
l5a04:   mov       bx,cx                    ; pointer in of video memory
         shl       bx,1                     ; offset in of video memory
         mov       es:[bx],ax
         loop      l5a04
         ret

l59fe    ENDP

; -----------------------------------------------------------------------------
;        handling of shift of base at of shift of rocket
; -----------------------------------------------------------------------------

l5a0e    PROC      NEAR

; ------ of acceleration of shift of base

         mov       al,ds:[da75c]            ; acceleration of shift of base X
         shr       al,1                     ; is of acceleration = 0 ?
         jnz       l5a17                    ; is some of acceleration
         mov       al,1                     ; limit to 1
l5a17:   mov       dl,al

; ------ of resolution of direction of shift

         test      byte ptr ds:[da736],80h  ; command right ?
         jz        l5a44                    ; shift right
         test      byte ptr ds:[da736],10h  ; command left ?
         jz        l5a52                    ; shift left

; ------ direction direct - of deceleration of shift

         mov       al,ds:[da755]            ; shift of base at of shift of rocket
         test      al,80h                   ; is negative shift ?
         jz        l5a39                    ; is positive shift
         add       al,dl                    ; decrease of speed by direction to +
         test      al,80h                   ; overflow across 0 ?
         jnz       l5a5d                    ; not overflow across 0
         mov       al,0                     ; limit to 0
         jmp       short l5a5d
         nop
l5a39:   sub       al,dl                    ; decrease of speed by direction to -
         test      al,80h                   ; overflow of numbers ?
         jz        l5a5d                    ; not overflow of numbers
         mov       al,0                     ; limit to 0
         jmp       short l5a5d
         nop

; ------ shift right

l5a44:   mov       al,ds:[da755]            ; shift of base at of shift of rocket
         sub       al,ds:[da75c]            ; acceleration of shift of base X
         jno       l5a5d                    ; not overflow
         mov       al,80h                   ; limit of speed
         jmp       short l5a5d
         nop

; ------ shift left

l5a52:   mov       al,ds:[da755]            ; shift of base at of shift of rocket
         add       al,ds:[da75c]            ; acceleration of shift of base X
         jno       l5a5d                    ; not overflow
         mov       al,7fh                   ; limit of speed
l5a5d:   mov       ds:[da755],al            ; shift of base at of shift of rocket
         ret

l5a0e    ENDP

; -----------------------------------------------------------------------------
;    display of text DS:SI (1. word = position and row)
; -----------------------------------------------------------------------------

l5a61    PROC      NEAR

; ------ of turning off of cursor

         mov       ah,1
         mov       ch,60h
         int       10h                      ; setting of cursor - of turning off

; ------ of setting of default of row and position of cursor

         mov       ah,2
         mov       dl,ds:[si]               ; position
         inc       si
         mov       dh,ds:[si]               ; row
         mov       bh,0                     ; page 0
         int       10h                      ; setting position of cursor

; ------ display of character of text

         mov       ah,9                     ; function display of character
         mov       bh,0                     ; page 0
         mov       cx,1                     ; 1 character to display
         inc       si
         mov       al,ds:[si]               ; character to display
         mov       bl,0fh                   ; color of text
l5a7e:   cmp       al,0ffh                  ; is end of text ?
         je        l5a91                    ; end of text
         int       10h                      ; display of character

; ------ of setting next position of cursor

         inc       dl                       ; increase position to of row
         mov       ah,2
         int       10h                      ; setting position of cursor
         inc       si
         mov       al,ds:[si]               ; next character to display
         mov       ah,9
         jmp       short l5a7e              ; display next of character of text
l5a91:   ret

l5a61    ENDP

; -----------------------------------------------------------------------------
;    display of intro to scene (only for subscene 0)
; -----------------------------------------------------------------------------

l5a92    PROC      NEAR

; ------ test, whether itself displays intro to scene

         cmp       byte ptr ds:[da73f],0    ; 0FFh=displays itself intro of scene; 0=not
         jne       l5a9a                    ; intro to scene itself displays
         ret

; ------ erase of video memory

l5a9a:   call      l59fe                    ; erase of video memory

; ------ display of text "Entering Sector"

         mov       si,offset daa20          ; text "Entering Sector"
         call      l5a61                    ; display of text

; ------ of setting position of cursor for display of numbers section

         mov       ah,2
         mov       dh,10                    ; row to display of numbers of scene
         mov       dl,18                    ; position to display of numbers of scene
         mov       bh,0                     ; page 0
         sti
         int       10h                      ; setting of cursor

; ------ display of numbers section

         mov       al,ds:[da73e]            ; number of scene and subscene in BCD of shape
         daa                                ; correction of numbers of scene
         mov       cl,4                     ; number by rotation
         clc
         shr       al,cl                    ; number section
         add       al,"0"                   ; correction to digit ASCII
         mov       bl,0fh                   ; color to display of character
         call      l5b2d                    ; display of character to position of cursor

; ------ display separator dots

         mov       ah,2
         inc       dl                       ; following position
         int       10h                      ; setting of cursor
         mov       al,"."                   ; separator dot
         call      l5b2d                    ; display of character to position of cursor

; ------ display of numbers subscene

         mov       ah,2
         inc       dl                       ; increase position to of row
         int       10h                      ; setting of cursor
         mov       al,ds:[da73e]            ; number of scene and subscene in BCD of shape
         daa                                ; correction of numbers
         and       al,0fh                   ; number subscene
         add       al,"0"                   ; correction to digit ASCII
         call      l5b2d                    ; display of character to position of cursor

; ------ preparation to generation of intro of tone at of start of scene

         mov       word ptr ds:[da7c0],200  ; number of step of intro of tone
         mov       word ptr ds:[da7c2],3000 ; initial tone of intro of tone
         cli

; ------ generation decreasing words of tone

l5ae7:   mov       si,ds:[da7c2]            ; separating constant of tone
         mov       cx,800h                  ; length of tone
         call      l5b18                    ; tone (constant SI, length CX)

; ------ generation increasing words of tone

         mov       si,10000                 ; default constant for 2. word
         sub       si,ds:[da7c2]            ; difference - increasing word
         mov       cx,800h                  ; length of tone
         call      l5b18                    ; tone (constant SI, length CX)

; ------ preparation for next step of tone

         mov       ax,ds:[da7c2]            ; separating constant of tone
         add       ax,20h                   ; increase separating of constant
         mov       ds:[da7c2],ax            ; new separating constant
         dec       word ptr ds:[da7c0]      ; counter of step of tone
         jnz       l5ae7                    ; generation next of step of tone
         sti

; ------ of turning off of sound of generator

         in        al,[61h]
         and       al,0fch
         out       [61h],al                 ; turning off of sound of generator

; ------ erase of video memory

         call      l59fe                    ; erase of video memory
         ret

l5a92    ENDP

; -----------------------------------------------------------------------------
;    tone (constant SI, length CX)
; -----------------------------------------------------------------------------

l5b18    PROC      NEAR

; ------ of turning on of input to speaker

         in        al,[61h]
         or        al,3                     ; turning on of input
         out       [61h],al                 ; turning on of input to speaker

; ------ of setting separating of constant SI of generator

         mov       al,0b6h
         out       [43h],al                 ; command for of setting of counter
         mov       ax,si
         out       [42h],al
         mov       al,ah
         out       [42h],al

; ------ delay

l5b2a:   loop      l5b2a                    ; delay
         ret

l5b18    ENDP

; -----------------------------------------------------------------------------
;    display of character to position of cursor
; -----------------------------------------------------------------------------

l5b2d    PROC      NEAR

         push      ax
         push      cx
         mov       ah,9
         mov       cx,1
         int       10h                      ; display of character
         pop       cx
         pop       ax
         ret

l5b2d    ENDP

; -----------------------------------------------------------------------------
; display of numbers BCD 6 digits (DS:DI=pointer of numbers, DX=position, cursor set)
; -----------------------------------------------------------------------------

l5b39    PROC      NEAR

; ------ display of higher of character of numbers

         mov       cx,3                     ; number of pair of numbers
l5b3c:   mov       al,ds:[di]               ; higher digits
         shr       al,1
         shr       al,1
         shr       al,1
         shr       al,1                     ; preparation higher of tetrade of byte
         add       al,30h                   ; correction to character ASCII
         call      l5b2d                    ; display of character to position of cursor

; ------ of setting new position of cursor

         mov       ah,2
         inc       dl                       ; increase position to of row
         int       10h                      ; setting new position of cursor

; ------ display lower digits of numbers

         mov       al,ds:[di]               ; number
         and       al,0fh                   ; lower tetrade
         add       al,30h                   ; correction to character ASCII
         call      l5b2d                    ; display of character to position of cursor

; ------ of setting position of cursor

         mov       ah,2
         inc       dl                       ; increase position of cursor
         int       10h                      ; setting position of cursor
         inc       di                       ; increase of pointer in of text
         loop      l5b3c                    ; next pair digits
         ret

l5b39    ENDP

         db        12 dup(0)

; ------ addresses of handling

l5b70    label     word
         dw        offset l5c63 + KORIG     ; 0
         dw        offset l5c5a + KORIG     ; 1
         dw        offset l5c43 + KORIG     ; 2
         dw        offset l5c72 + KORIG     ; 3
         dw        offset l5c7c + KORIG     ; 4
         dw        offset l5c51 + KORIG     ; 5
         dw        offset l5cf7 + KORIG     ; 6
         dw        offset l5d97 + KORIG     ; 7

; -----------------------------------------------------------------------------
;    display and handling of movement of all of object
; -----------------------------------------------------------------------------
;þ
l5b80    PROC      NEAR

; ------ preparation to handling of all of object

         mov       ax,0
         mov       di,0                     ; pointer in table of object
         mov       cx,MAXOBJ                ; number of object
         mov       byte ptr ds:[da71e],0ffh ; line of found of object
         mov       byte ptr ds:[da71f],0    ; flag finding of object to display.

; ------ finding of furthest of object to display

l5b93:   cmp       byte ptr ds:[di+da688],0 ; is some object ?
         je        l5bbb                    ; not none object
         test      byte ptr ds:[di+da688+7],80h ; was object already handled ?
         jnz       l5bbb                    ; was already handled
         mov       byte ptr ds:[da71f],0ffh ; flag finding of object to display.
         mov       al,ds:[da71e]            ; line so far of found of object
         cmp       al,ds:[di+da688+2]       ; is this object furthest ?
         jb        l5bbb                    ; not furthest
         mov       al,ds:[di+da688+2]       ; line Y new of object
         mov       ds:[da71e],al            ; storage lines of object
         mov       ax,di                    ; offset definition of object
         mov       ds:[da720],al            ; storage of offset of object
l5bbb:   add       di,8                     ; address next of object
         loop      l5b93                    ; next object

; ------ test, whether was found some object to display

         cmp       byte ptr ds:[da71f],0    ; was found some object ?
         jne       l5bd8                    ; was found some object

; ------ are already all objects - zeroing of all of flag display of object

         mov       di,0                     ; offset in table of object
         mov       cx,MAXOBJ                ; number of object in table
l5bcd:   and       byte ptr ds:[di+da688+7],7fh ; zeroing of flag display
         add       di,8                     ; address next of object
         loop      l5bcd                    ; next object
         ret

; ------ erase of old of picture of object

l5bd8:   mov       al,ds:[da720]            ; offset of object to display
         mov       ah,0
         mov       di,ax                    ; offset definition of object
         or        byte ptr ds:[di+da688+7],80h ; flag display of object
         call      l5f51                    ; preparation to display of object
         jnc       l5bec                    ; object was not displayed
         call      l5287                    ; erase of old of picture of object

; ------ handling of movement of object

l5bec:   mov       al,ds:[da720]            ; offset definition of object to shows.
         mov       ah,0
         mov       si,ax                    ; offset definition of object
         call      l5f7b                    ; handling of movement of object
         jc        l5c0a                    ; object was cancelled

; ------ display of object (to new position)

         mov       al,ds:[da720]            ; offset definition of object
         mov       ah,0
         mov       di,ax                    ; offset definition of object
         call      l5f51                    ; preparation to display of object
         jnc       l5c07                    ; object itself will not to display
         call      l5232                    ; display of picture of object
l5c07:   jmp       l5b80                    ; display next of object

; ------ object was cancelled - cancel of object from of table

l5c0a:   mov       al,ds:[da720]            ; offset definition of object
         mov       ah,0
         mov       di,ax                    ; offset definition of object
         mov       byte ptr ds:[di+da688],0 ; cancel of object from of table
         jmp       l5b80                    ; display next of object

l5b80    ENDP

; -----------------------------------------------------------------------------
;        handling of movement of object (interpretation of internal of language)
; -----------------------------------------------------------------------------
; bit 7 = 0: change coordinates
;                            bit 0 until bit 6 = increment coordinates Y
;     follows status byte for X and size:
;                            bit 0: 1=increase of increment X; 0=of decrease of increment X
;                            bit 1: 1=decrease of object; 0=enlargement of object
;                            bit 2: 1=direction of shift Y down, 0=direction up
;                            bit 3: 1=direction of shift X right, 0=direction left
;                            bit 4: 1=change of increment coordinates X
;                            bit 5: 1=change of size of object
;                            bit 6: 1=has to be shift in of direction Y (direction bit 2)
;                            bit 7: 1=has to be shift in of direction X (direction bit 3)
; bit 7 = 1: control command
;            bit 0 until bit 6 = command:
;                  0 = of setting new of offset of pointer of action (follows word of offset)
;                  1 = of setting of type of object (follows byte of type of object)
;                  2 = end of movement
;                  3 = of calls of subroutine (storage current of pointer, follows word)
;                  4 = return from of subroutine (return current of pointer)
;                  5 = of setting of increment coordinates X (follows byte of increment X)
;                  6 = test passing of rocket by gate
;                  7 = generation new of movement of object 17 or 18
; -----------------------------------------------------------------------------
;þ
l5c19    PROC      NEAR

; ------ jump to handling of object

         inc       word ptr ds:[di+da640]   ; increase of pointer of action of object
l5c1d:   mov       bx,ds:[di+da640]         ; address of movement
         mov       bl,ds:[bx]               ; type of movement
         test      bl,80h
         jz        l5c8e                    ; is change coordinates
l5c28:   and       bl,7fh                   ; number of object
         cmp       bl,8
         jae       l5c28                    ; ???
         shl       bl,1
         mov       bh,0
         mov       ax,cs:[bx+l5b70 + KORIG] ; address of handling of object
         mov       bl,ds:[da720]            ; offset definition of object
         mov       bh,0
         mov       si,bx                    ; offset definition of object
         jmp       ax                       ; jump to handling of movement

; ------ 2: end of movement

l5c43:   cmp       byte ptr ds:[si+da688],1 ; type of object = column ?
         jne       l5c4f                    ; not it column
         mov       byte ptr ds:[da745],0    ; flag of end of movement of column
l5c4f:   stc
         ret

; ------ 5: of setting of increment coordinates X (follows byte of increment X)

l5c51:   call      l5f42                    ; next byte from of table of action
         mov       ds:[si+da688+5],al       ; increment coordinates X
         jmp       short l5c1d

; ------ 1: of setting of type of object (follows byte of type of object)

l5c5a:   call      l5f42                    ; next byte from of table of action
         mov       ds:[si+da688],al         ; setting of type of object
         jmp       short l5c1d

; ------ 0: of setting new of offset of pointer of action (follows word of offset)

l5c63:   call      l5f42                    ; next byte from of table of action
         mov       bx,ds:[di+da640]         ; table of action of object
         mov       ah,ds:[bx]
         mov       ds:[di+da640],ax         ; table of action of object
         jmp       short l5c1d

; ------ 3: of calls of subroutine (storage current of pointer, follows word)

l5c72:   mov       ax,ds:[di+da640]         ; table of action of object
         mov       ds:[di+da660],ax         ; table of storage of addresses of action of object
         jmp       short l5c63

; ------ 4: return from of subroutine (return current of pointer)

l5c7c:   mov       ax,ds:[di+da660]         ; table of storage of addresses of action of object
         mov       ds:[di+da640],ax         ; table of action of object
         inc       word ptr ds:[di+da640]   ; increase of pointer action
         inc       word ptr ds:[di+da640]   ; increase of pointer action
         jmp       short l5c19


; ====== change coordinates of object (bit 7 = 0)

; ------ of setting of increment Y

l5c8e:   mov       ds:[si+da688+6],bl       ; increment coordinates Y

; ------ flag word of object (and change coordinates X)

         inc       word ptr ds:[di+da640]   ; table of action of object
         mov       bx,ds:[di+da640]         ; table of action of object
         mov       al,ds:[bx]               ; flags
         mov       ds:[da717],al            ; flags of object

; ------ test, whether is change of size of object

         test      al,20h                   ; requires itself change of size ?
         jz        l5cc9                    ; not change of size
         test      byte ptr ds:[da717],2    ; is decrease of object ?
         jz        l5cbb                    ; is enlargement of object

; ------ decrease of size of object

         mov       al,ds:[si+da688+3]       ; size of object
         inc       al                       ; decrease of object
         cmp       al,10                    ; maximal size
         jae       l5cc9                    ; is already maximal size
         mov       ds:[si+da688+3],al       ; size of object
         jmp       short l5cc9
         nop

; ------ enlargement of size of object

l5cbb:   mov       al,ds:[si+da688+3]         ; size of object
         dec       al
         cmp       al,0ffh
         jz        l5cc9
         mov       ds:[si+da688+3],al         ; size of object

; ------ test, whether is change of speed X

l5cc9:   test      byte ptr ds:[da717],10h  ; is change of increment X ?
         jz        l5ce6                    ; not
         test      byte ptr ds:[da717],1    ; is of decrease of increment X ?
         jz        l5ce8                    ; is of decrease of increment X

; ------ increase of increment X

         mov       al,ds:[si+da688+5]       ; increment X
         clc
         adc       al,8                     ; increase of increment X
         jnc       l5ce2
         mov       al,0ffh                  ; limit
l5ce2:   mov       ds:[si+da688+5],al       ; new increment X
l5ce6:   clc
         ret

; ------ of decrease of increment X

l5ce8:   mov       al,ds:[si+da688+5]       ; increment X
         clc
         sbb       al,8                     ; decrease
         jz        l5cf3
         jnc       l5ce2
l5cf3:   mov       al,1                     ; limit of increment
         jmp       short l5ce2

; ------ 6: test passing of rocket by gate

l5cf7:   cmp       byte ptr ds:[da745],0
         jnz       l5d0a
         mov       al,ds:[si+da688+1]         ; position of object X
         or        al,1
         mov       ds:[da745],al
         jmp       l5c19                    ; next step of movement

; ------ finding gates in table of object

l5d0a:   push      di
         mov       di,0
         mov       cx,10h
l5d11:   cmp       byte ptr ds:[di+da688],1 ; type of object = column ?
         jne       l5d26
         cmp       di,si
         je        l5d26                    ; is it same column
         mov       al,ds:[di+da688+1]         ; position of object X
         mov       ds:[da745],al
         jmp       short l5d2f
         nop

l5d26:   add       di,8
         loop      l5d11
         pop       di
         jmp       short l5d80
         nop

; ------ test, whether plane passed by gate

l5d2f:   pop       di
         mov       al,ds:[da759]            ; position of plane horizontally X
         add       al,8                     ; reserve
         cmp       al,ds:[si+da688+1]         ; position of object X
         jb        l5d44
         cmp       al,ds:[da745]
         jb        l5d4a
         jmp       short l5d80
         nop
l5d44:   cmp       al,ds:[da745]
         jb        l5d80
l5d4a:   mov       ds:[da686],si
         mov       ds:[da684],di

; ------ increase score of passing by gate

         mov       ax,500h                  ; score for passing by gate
         call      l63b2                    ; increase score about AX

; ------ of decrease number of remaining of gates

         cmp       byte ptr ds:[da739],0    ; flag, that itself has to pass with gates
         jne       l5d68
         dec       byte ptr ds:[da763]      ; decrease of counter of gates
         jnz       l5d68                    ; are not still all gates
         jmp       l64dc                    ; new scene
l5d68:   call      l5db0                    ; display number of remaining of gates
         mov       al,8
         call      l680e                    ; sound signalizing - gate

; ------ handling of object

         mov       di,ds:[da684]
         mov       si,ds:[da686]
l5d78:   mov       byte ptr ds:[da745],0
         jmp       l5c19

l5d80:   mov       ds:[da684],di
         mov       ds:[da686],si
         mov       al,7
         call      l680e                    ; sound signalizing
         mov       di,ds:[da684]
         mov       si,ds:[da686]
         jmp       short l5d78

; ------ 7: generation new of movement of object 17 or 18

l5d97:   call      l6160                    ; generator random
         test      al,80h
         jnz       l5da3
         mov       al,12h
         jmp       short l5da5
         nop

l5da3:   mov       al,11h
l5da5:   call      l614a                    ; insertion of object to of table of action
         or        byte ptr ds:[si+da688+7],10h
         jmp       l5c19

l5c19    ENDP

; -----------------------------------------------------------------------------
;    display number of remaining of gates to passing/of disk to hit by fire
; -----------------------------------------------------------------------------

l5db0    PROC      NEAR

; ------ of determination colors background for erase empty position

         mov       dh,055h                  ; blue-green
         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l5dbb                    ; is displayed ground
         mov       dh,0                     ; otherwise black color

; ------ determination number of remaining of gates/of disk to display

l5dbb:   mov       si,23                    ; initial line to display
         mov       di,0                     ; pointer in of picture of disk
         mov       dl,ds:[da763]            ; number of remaining of gates/of disk
         cmp       dl,20                    ; is less of gates/of disk than 20 ?
         jb        l5dd7                    ; is less of gates than 20
         mov       byte ptr ds:[da716],20   ; limit number of gates/of disk to 20
         mov       byte ptr ds:[da717],0    ; none remains none position
         jmp       short l5de4
         nop
l5dd7:   mov       ds:[da716],dl            ; number of gates/of disk to passing
         mov       byte ptr ds:[da717],20   ; total number of gates/of disk = 20
         sub       ds:[da717],dl            ; number of remaining of positions to erase

; ------ preparation to display of one lines

l5de4:   mov       bx,si                    ; number of videoline
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address in of video memory

; ------ display of one lines of gates

         mov       dl,ds:[da716]            ; number of positions to display
l5df0:   mov       cx,3                     ; number of byte to of line
l5df3:   mov       al,ds:[di+da470]         ; byte of picture
         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l5e00                    ; is displayed
         xor       al,55h                   ; change colors
l5e00:   mov       es:[bx],al               ; save of byte
         inc       di                       ; pointer of picture
         inc       bx                       ; address in of video memory
         loop      l5df3                    ; next byte to of row
         sub       di,3                     ; return addresses of picture
         dec       dl                       ; counter of positions to display
         jnz       l5df0                    ; display next position

; ------ erase of one lines of remaining of positions

         cmp       byte ptr ds:[da717],0    ; remaining some position to erase ?
         jz        l5e28                    ; none remains none position to erase
         mov       dl,ds:[da717]            ; number of positions to erase
l5e19:   mov       cx,3                     ; number of byte to of line
         mov       al,dh                    ; color background
l5e1e:   mov       es:[bx],al               ; display of byte
         inc       bx                       ; address in of video memory
         loop      l5e1e                    ; next byte
         dec       dl                       ; counter of positions to erase
         jnz       l5e19                    ; erase next position

; ------ preparation for next of line

l5e28:   add       di,3                     ; increase of offset in of picture
         inc       si                       ; increase of numbers lines
         cmp       si,31                    ; is already last line ?
         jne       l5de4                    ; not - next line
         ret

l5db0    ENDP


l5e32    db        0                        ; coordinates at generation of disk
         db        25h
         db        4ah
         db        6fh

; -----------------------------------------------------------------------------
;    generation shot
; -----------------------------------------------------------------------------

l5e36    PROC      NEAR

; ------ test, whether can to be next shot

         test      byte ptr ds:[da736],20h  ; firing ?
         jnz       l5e49                    ; not firing
         cmp       byte ptr ds:[da741],0    ; can to be next shot ?
         je        l5e4f                    ; can to be next shot
         dec       byte ptr ds:[da741]      ; counter of delay between with shots
         ret
l5e49:   mov       byte ptr ds:[da741],0    ; cancel of counter of delay shot
         ret

; ------ creation of pointer of object

l5e4f:   mov       di,5                     ; number of object = shot
         mov       si,0                     ; initial offset in table
         call      l5f17                    ; insert of object to of table of object
         jc        l5e86                    ; not free item of pointer

; ------ position shots X

         mov       al,ds:[da759]            ; position of plane horizontally X
         add       al,8                     ; position of object = center of plane
         mov       ds:[si+da688+1],al       ; position shots X

; ------ position shots Y

         mov       al,ds:[da75a]            ; position of plane vertically Y
         sub       al,3                     ; line of object = above by plane
         mov       ds:[si+da688+2],al       ; coordinates shots Y

; ------ other parameters of object

         mov       byte ptr ds:[si+da688+5],200 ; increment coordinates X
         mov       byte ptr ds:[si+da688+3],5 ; size of object = 5
         mov       al,0                     ; number of movement - shot
         call      l614a                    ; insertion of object to of table of action

; ------ preparation for next shot

         mov       al,ds:[da76c]            ; speed firing
         mov       ds:[da741],al            ; delay between with shots

; ------ sound indication shots

         mov       al,1                     ; number melody - firing
         call      l680e                    ; sound indication firing
l5e86:   ret

l5e36    ENDP

; -----------------------------------------------------------------------------
;    generation of disk
; -----------------------------------------------------------------------------

l5e87    PROC      NEAR

; ------ test, whether is enabled generation of disk

         test      byte ptr ds:[da769],8    ; enabled generation of disk ?
         jz        l5eb6                    ; does not require itself generation of disk
         test      byte ptr ds:[da769],4    ; is enabled only one group ?
         jz        l5eab                    ; is possible more of disk

; ------ test, whether is already generated disk (if is enabled only 1 group)

         mov       di,0                     ; pointer in table of object
l5e98:   cmp       byte ptr ds:[di+da688],2 ; found disk ?
         je        l5eb6                    ; is already generated - will not next
         add       di,8                     ; next object
         cmp       di,8*MAXOBJ              ; are already all objects ?
         jne       l5e98                    ; next object
         jmp       short l5eb7              ; disk not found - generation of disk
         nop

; ------ counter for generation next of disk

l5eab:   cmp       byte ptr ds:[da743],0    ; is already hour for next disk ?
         je        l5eb7                    ; can to be next disk
         dec       byte ptr ds:[da743]      ; reading of counter generation of disk
l5eb6:   ret

; ------ determination number of disk to generation

l5eb7:   call      l6160                    ; generator random
         and       al,3                     ; 1 until 4 disks
         mov       ds:[da735],al            ; number of disk to generation - 1

; ------ determination position X of disk

l5ebf:   call      l6160                    ; generator random
         add       al,30                    ; initial coordinates X
         cmp       al,180                   ; maximal coordinates X
         ja        l5ebf                    ; not enabled coordinates - again
         mov       ds:[da734],al            ; initial position generate. of disk X

; ------ determination of numbers of direction of movement of disk

         call      l6160                    ; generator random
         and       al,3                     ; 0 until 3
         add       al,3                     ; 3 until 6
         mov       ds:[da733],al            ; number of direction of movement

; ------ generation of one of disk

l5ed5:   mov       di,2                     ; object = disk
         call      l5f14                    ; insert of object to of table of object
         jc        l5eb6

; ------ generation of movement of disk

         mov       al,ds:[da733]            ; direction of movement of disk
         call      l614a                    ; insertion of object to of table of action

; ------ position of disk

         mov       al,ds:[da734]            ; default position of disk X
         mov       ds:[si+da688+1],al       ; position of object X

; ------ delay and coordinates Y of disk

         mov       al,ds:[da735]            ; number of disk to generation - 1
         mov       ah,0
         mov       di,ax                    ; number of disk to generation - 1
         mov       al,cs:[di+l5e32 + KORIG]
         mov       ds:[si+da688+6],al
         add       al,144
         mov       ds:[si+da688+2],al         ; coordinates of object Y
         mov       al,ds:[da75f]
         mov       ds:[si+da688+5],al

; ------ next disk

         dec       byte ptr ds:[da735]      ; number generated of disk
         jns       l5ed5                    ; next disk
         mov       al,ds:[da75e]            ; speed generation of disk
         mov       ds:[da743],al            ; counter for generation next of disk
         ret

l5e87    ENDP

; -----------------------------------------------------------------------------
;    insert of object to of table of object (Cy=not found free item)
; -----------------------------------------------------------------------------

l5f14    PROC      NEAR

         mov       si,10h                   ; from items 2

; ====== here itself jumps itself by entry of start search SI

; ------ finding free items in table

l5f17:   cmp       si,8*MAXOBJ              ; is end of table ?
         jae       l5f29                    ; end of table
         cmp       byte ptr ds:[si+da688],0 ; is item free ?
         je        l5f2b                    ; found free item
         add       si,8                     ; increase of pointer in table
         jmp       short l5f17              ; next item
l5f29:   stc                                ; flag, that table is already full
         ret

; ------ of initialization of pointer of object

l5f2b:   mov       ax,di                    ; number of object
         mov       ds:[si+da688],al         ; type of object
         mov       cx,7                     ; number of byte of pointer to erase
         inc       si
l5f35:   mov       byte ptr ds:[si+da688],0 ; erase of byte items
         inc       si
         loop      l5f35                    ; next byte
         sub       si,8                     ; address of pointer
         clc                                ; flag finding items
         ret

l5f14    ENDP

; -----------------------------------------------------------------------------
;        next byte from of table of action of object
; -----------------------------------------------------------------------------

l5f42    PROC      NEAR

         push      bx
         mov       bx,ds:[di+da640]         ; table of action of object
         inc       bx
         mov       al,ds:[bx]               ; next byte from of table of action
         inc       bx
         mov       ds:[di+da640],bx         ; table of action of object
         pop       bx
         ret

l5f42    ENDP

; -----------------------------------------------------------------------------
;    preparation to display/erase of object (DI=offset definition of object)
; -----------------------------------------------------------------------------

l5f51    PROC      NEAR

; ------ test, whether is object too much far

         cmp       byte ptr ds:[di+da688+3],MAXFAZE ; is object visible ?
         jne       l5f5a                    ; is visible
         clc                                ; flag, that object itself do not display
         ret

; ------ determination of numbers of picture to display

l5f5a:   mov       al,ds:[di+da688]         ; type of object
         mov       ah,0
         mul       byte ptr ds:[da715]      ; * number of phase to object
         add       al,ds:[di+da688+3]       ; + phase of object -> number of picture
         mov       ds:[da732],al            ; number of picture to display

; ------ determination coordinates of picture to display

         mov       al,ds:[di+da688+1]       ; position of object X
         mov       ds:[da733],al            ; position to display of picture
         mov       al,ds:[di+da688+2]       ; line of object Y
         mov       ds:[da734],al            ; number lines to display of picture
         stc                                ; flag, that itself picture displays
         ret

l5f51    ENDP

; -----------------------------------------------------------------------------
;        Handling of movement of object (SI=offset definition of object)
; -----------------------------------------------------------------------------
;þ
l5f7b    PROC      NEAR

; ------ pointer in table of action of object

         mov       di,si                    ; offset in table of object
         shr       di,1
         shr       di,1                     ;
         mov       word ptr ds:[da71a],di   ; offset in table of action

; ------

l5f85:   cmp       byte ptr ds:[si+da688+6],0 ; increment Y - moves itself ?
         jne       l5f92                    ; object itself moves
         call      l5c19                    ; handling of object
         jnc       l5f85
         ret

; ------ speed of movement shots

l5f92:   cmp       byte ptr ds:[si+da688],5 ; type of object = shot ?
         jnz       l5fa1
         mov       byte ptr ds:[da718],0    ; speed of movement shots minimal
         jmp       short l5fb5
         nop

; ------ determination of speed of movement (far objects itself move slower)

l5fa1:   mov       al,9
         sub       al,ds:[si+da688+3]         ; size of object
         mov       ah,0
         mul       byte ptr ds:[da758]      ; speed of flight (30 until 120)
         mov       ds:[da718],ah            ; speed of movement of object
         shl       byte ptr ds:[da718],1    ; speed of movement of object

l5fb5:   mov       di,word ptr ds:[da71a]   ; offset of start displayed of picture
         mov       al,ds:[si+da688+4]
         mov       ds:[da717],al            ;
         mov       cl,4
         shr       al,cl
         mov       ds:[da716],al            ; increment

         mov       al,ds:[da717]
         mov       ah,0
         mov       bl,ds:[si+da688+5]       ; increment coordinates X
         mov       bh,0
         add       ax,bx
         mov       ds:[si+da688+4],al

         shr       ax,cl                    ; /16
         add       al,ds:[da718]            ; speed of movement of object
         sub       al,ds:[da716]
l5fe2:   mov       ds:[da716],al            ; increment

         mov       di,word ptr ds:[da71a]   ; offset of start displayed of picture
         mov       bx,ds:[di+da640]         ; table of action of object
         mov       al,ds:[bx]
         mov       ds:[da719],al            ; parameters of movement

         mov       al,ds:[da716]            ; increment in of direction Y
         cmp       al,0
         je        l6029
         clc
         sbb       al,ds:[si+da688+6]       ; increment coordinates Y
         jnc       l6010
         xor       al,0ffh                  ; negation
         add       al,1
         mov       ds:[si+da688+6],al       ; increment coordinates Y
         call      l609b                    ; shift of object in of direction X or Y
         jnc       l6029
         jmp       l6099
l6010:   mov       ds:[da718],al            ; speed of movement of object
         mov       al,ds:[si+da688+6]       ; increment coordinates Y
         mov       ds:[da716],al            ; increment in of direction Y
         call      l609b                    ; shift of object in of direction X or Y
         jc        l6099
         call      l5c19                    ; handling of movement of object
         jc        l6099
         mov       al,ds:[da718]            ; speed of movement of object
         jmp       short l5fe2

l6029:   cmp       byte ptr ds:[si+da688],7 ; type of object = explosion
         jz        l6037
         cmp       byte ptr ds:[si+da688],4 ; type of object = bomb of ship
         jnc       l6097

; ------ explosion

l6037:   mov       al,ds:[si+da688+3]         ; size of object
         mov       ah,0
         mov       di,ax
         cmp       di,9
         jz        l6097

         mov       al,ds:[di+da709]
         mov       ds:[da716],al            ; increment

         mov       al,ds:[da755]            ; shift of base at of shift of rocket
         mov       dl,al
         test      al,80h
         jz        l6058
         xor       al,0ffh
         add       al,1
l6058:   shr       al,1
         dec       byte ptr ds:[da716]      ; increment
         jnz       l6058
         test      dl,80h
         jz        l6069
         xor       al,0ffh
         add       al,1
l6069:   mov       dl,al
         clc
         add       ds:[si+da688+1],al         ; position of object X
         jc        l6092
         test      dl,80h
         jz        l6097
l6077:   cmp       byte ptr ds:[si+da688],1 ; type of object =
         jnz       l6099
         cmp       byte ptr ds:[da745],0
         jz        l6099
         mov       al,7
         call      l680e                    ; sound signalizing
         mov       byte ptr ds:[da745],0
         jmp       short l6099
         nop
l6092:   test      dl,80h
         jz        l6077
l6097:   clc
         ret
l6099:   stc
         ret

l5f7b    ENDP

; -----------------------------------------------------------------------------
;        shift of object in of direction X or Y
; -----------------------------------------------------------------------------
; Input: SI=pointer definition of object
;        [da716] = increment
;        [da719] = parameters
;                     bit 7: 1=has to be shift in of direction X
;                     bit 6: 1=has to be shift in of direction Y
;                     bit 3: 1=direction right, 0=direction left
;                     bit 2: 1=direction down, 0=direction up
; -----------------------------------------------------------------------------

l609b    PROC      NEAR

         call      l60a9                    ; shift in of direction X
         jc        l60c4
         inc       si
         call      l60a9                    ; shift in of direction Y
         jc        l60c4
         dec       si
l60a7:   clc
         ret

l609b    ENDP

; -----------------------------------------------------------------------------
;        shift of object in given of direction
; -----------------------------------------------------------------------------

l60a9    PROC      NEAR

; ------ test, whether is shift of object

         rol       byte ptr ds:[da719],1    ; has to be shift obj. in given of direction ?
         jnc       l60a7                    ; not shift of object
         test      byte ptr ds:[da719],10h  ; is direction right (down) ?
         jz        l60c6                    ; is direction left (up)

; ------ shift of object right (down)

         mov       al,ds:[si+da688+1]       ; position of object X (Y)
         add       al,ds:[da716]            ; increment
         mov       ds:[si+da688+1],al       ; position of object X (Y)
         jnc       l60a7                    ; operation OK
l60c4:   stc
         ret

; ------ shift of object left (up)

l60c6:   mov       al,ds:[da716]
         clc
         sbb       ds:[si+da688+1],al       ; position of object X (Y)
         jnc       l60a7
         jmp       short l60c4

l60a9    ENDP

; -----------------------------------------------------------------------------
;    generation new gates
; -----------------------------------------------------------------------------

l60d2    PROC      NEAR

; ------ test, whether has to be generated new gate

         test      byte ptr ds:[da769],2    ; displayed ground ?
         jnz       l60f9                    ; not ground - are not gates
         cmp       byte ptr ds:[da742],0    ; counter generation next gates
         jnz       l60fa                    ; not still next gate

; ------ generation new gates

         mov       di,1                     ; object = column
         call      l5f14                    ; generation of left of column
         jc        l60f9                    ; buffer of object full
         mov       bx,si                    ; storage definition of column
         mov       di,1                     ; object = column
         call      l5f14                    ; generation of right of column
         jnc       l6100                    ; generation OK
         mov       si,bx                    ; address of left of column
         mov       byte ptr ds:[si+da688],0 ; again cancel of left of column
l60f9:   ret

; ------ reading of delay for next gate

l60fa:   dec       byte ptr ds:[da742]      ; counter for generation next gates
         jmp       short l60f9              ; end

; ------ generation position X of right of column

l6100:   call      l6160                    ; generator up
         cmp       al,200                   ; position 200 ?
         jae       l6100                    ; too much big position - again
         mov       ds:[si+da688+1],al       ; position of right of column X

; ------ generation position X of left of column

         xchg      si,bx                    ; definition of left of column
         clc
         sbb       al,ds:[da765]            ; width gates
         jc        l6100                    ; gate too much left - again
         cmp       al,50                    ; minimal position
         jbe       l6100                    ; low position - again
         mov       ds:[si+da688+1],al       ; position of left of column X

; ------ parameters gates

         mov       byte ptr ds:[si+da688+7],8 ; direction of movement shot left
         mov       byte ptr ds:[si+da688+3],9 ; size of object - so far not
         mov       byte ptr ds:[bx+da688+3],9 ; size of object - so far not
         mov       byte ptr ds:[si+da688+5],32 ; increment coordinates
         mov       byte ptr ds:[bx+da688+5],32 ; increment coordinates

; ------ defining of movement gates

         mov       ax,1                     ; movement of left of column
         call      l614a                    ; insertion of object to of table of action
         xchg      si,bx
         mov       ax,2                     ; right gate
         call      l614a                    ; insertion of object to of table of action

; ------ counter for generation next gates

         mov       al,ds:[da75d]            ; speed generation of gates
         mov       ds:[da742],al            ; counter for generation next gates
         ret

l60d2    ENDP

; -----------------------------------------------------------------------------
;        Insertion of object to of table of movement
;        (SI=item in table of object, AL=number of movement)
; -----------------------------------------------------------------------------

l614a    PROC      NEAR

         push      si
         mov       di,si                    ; offset definition of object
         shr       di,1
         shr       di,1                     ; number of object * 2
         mov       ah,0
         mov       si,ax                    ; number of movement
         shl       si,1
         mov       ax,ds:[si+dad92]         ; address definition of movement
         mov       ds:[di+da640],ax         ; table of movement of object
         pop       si

l614a    ENDP

; -----------------------------------------------------------------------------
;    generator of random of numbers (byte)
; -----------------------------------------------------------------------------

l6160    PROC      NEAR

         push      bx
         inc       word ptr ds:[da680]      ; increase of pointer in of program
         cmp       word ptr ds:[da680],offset l680e + KORIG ; maximal address
         ja        l6175                    ; exceeded maximal address
         cmp       word ptr ds:[da680],offset l4eb0 + KORIG ; minimal address
         ja        l617c                    ; address is OK
l6175:   mov       bx,offset l4eb0 + KORIG  ; start of program
         mov       ds:[da680],bx            ; pointer of generator
l617c:   mov       bx,ds:[da680]            ; address in of program
         mov       al,cs:[bx]               ; byte from of program
         add       al,ds:[dad90]            ; correction of random of numbers
         add       al,0efh                  ; next of correction
         mov       ds:[dad90],al            ; new of correction for next
         pop       bx
         ret

l6160    ENDP

         dw        0

; -----------------------------------------------------------------------------
;    input of control from keyboard or of joystick
; -----------------------------------------------------------------------------

l6190    PROC      NEAR

; ------ test, whether remaining some fuel

         mov       al,ds:[da74c]            ; stock of fuel
         or        al,ds:[da74d]
         or        al,ds:[da74e]
         jnz       l61a0                    ; is still some fuel
         jmp       l627a                    ; occurred fuel - of deceleration

; ------ of resolution, whether is of control keyboard or by joystick

l61a0:   cmp       byte ptr ds:[da75b],0    ; is of control keyboard ?
         jne       l61aa                    ; is of control by joystick
         jmp       l6231                    ; is of control keyboard

; ------ test of interrupt of game (with key ESC)

l61aa:   call      l628a                    ; test of interrupt of game

; ------ waiting to start of pulse

         mov       dx,201h                  ; port of joystick
         cli
         out       dx,al                    ; initialization of joystick
l61b2:   in        al,dx
         and       al,3
         cmp       al,3
         jne       l61b2                    ; waiting to start of pulse

; ------ measurement of deflections X

         mov       ah,0
         mov       cx,0ffh                  ; counter of length of pulse
l61be:   in        al,dx                    ; input from of joystick
         or        al,ah                    ; flag of end measurement
         test      al,1                     ; is end of pulse X ?
         jnz       l61d1                    ; not or is end
         mov       ds:[da716],cl            ; aimed period X
         or        ah,1                     ; flag of end measurement X
         cmp       ah,3                     ; is end measurement ?
         jz        l61e3                    ; is end measurement

; ------ measurement of deflections Y

l61d1:   test      al,2                     ; is end of pulse Y ?
         jnz       l61e1                    ; is end of pulse Y
         mov       ds:[da717],cl            ; aimed period Y
         or        ah,2                     ; flag of end measurement Y
         cmp       ah,3                     ; is end measurement ?
         jz        l61e3                    ; end measurement
l61e1:   loop      l61be                    ; next measurement

; ------ up, increase of speed

l61e3:   sti
         mov       byte ptr ds:[da736],0ffh ; initialization - none command
         mov       ah,ds:[dc3d9]            ; top position of joystick
         cmp       ds:[da717],ah            ; is above top by position ?
         jb        l61f8                    ; not above top by position
         and       byte ptr ds:[da736],0fbh ; command up, increase of speed

; ------ down, of decrease of speed

l61f8:   mov       ah,ds:[dc3da]            ; bottom position of joystick
         cmp       ds:[da717],ah            ; is under bottom by position ?
         ja        l6207                    ; not under bottom by position
         and       byte ptr ds:[da736],0f7h ; command down, of decrease of speed

; ------ right

l6207:   mov       ah,ds:[dc3db]            ; right position of joystick
         cmp       ds:[da716],ah            ; is right position ?
         ja        l6216                    ; not right
         and       byte ptr ds:[da736],7fh  ; command right

; ------ left

l6216:   mov       ah,ds:[dc3dc]            ; left position of joystick
         cmp       ds:[da716],ah            ; is left position ?
         jb        l6225                    ; not left
         and       byte ptr ds:[da736],0efh ; command left

; ------ firing

l6225:   and       al,30h                   ; flag of buttons
         cmp       al,30h                   ; is firing ?
         je        l6230                    ; not firing
         and       byte ptr ds:[da736],0dfh ; flag firing
l6230:   ret

; ------ of turning on capslock NUM LOCK

l6231:   or        byte ptr ds:[da736],20h  ; cancel of flag firing
         push      ds
         mov       ax,40h
         mov       ds,ax                    ; DS <- 40h
         or        byte ptr ds:[17h],20h    ; turning on capslock NUM LOCK
         pop       ds

; ------ input of character from keyboard

         sti
         mov       ah,1
         int       16h                      ; test of state keyboard
         jz        l6279                    ; not pressed key
         mov       ah,0
         int       16h                      ; input of character from keyboard

; ------ up, increase of speed

         mov       dl,0fbh                  ; bit 2 - increase of speed
         cmp       ax,4838h                 ; key "8"
         je        l6275

; ------ down, of decrease of speed

         mov       dl,0f7h                  ; bit 3 - of decrease of speed
         cmp       ax,5032h                 ; key "2"
         je        l6275

; ------ right

         mov       dl,7fh                   ; bit 7 - right
         cmp       ax,4d36h                 ; key "6"
         je        l6275

; ------ left

         mov       dl,0efh                  ; bit 4 - left
         cmp       ax,4b34h                 ; key "4"
         je        l6275

; ------ firing

         mov       dl,0dfh                  ; bit 5 - firing
         cmp       ax,3920h                 ; space character
         je        l6275

; ------ otherwise test of interrupt of game

         call      l6295                    ; test of interrupt or of stopping of game
         mov       dl,0ffh                  ; command - none function
l6275:   mov       ds:[da736],dl            ; command
l6279:   ret

; ------ of deceleration - occurred fuel

l627a:   mov       al,0f7h                  ; command down, of decrease of speed
         mov       ds:[da736],al            ; command
         cmp       byte ptr ds:[da75a],66h  ; position of plane vertically Y
         jae       l6287
         ret

l6287:   jmp       l6551                    ; explosion of plane

l6190    ENDP

; -----------------------------------------------------------------------------
;    test of interrupt or pause of game
; -----------------------------------------------------------------------------

l628a    PROC      NEAR

; ------ input of character from keyboard

         sti
         mov       ah,1
         int       16h                      ; test of state keyboard
         jz        l62b2
         mov       ah,0
         int       16h                      ; input of character from keyboard

; ------ test, whether is of interrupt of game with key ESC

l6295:   cmp       ax,11bh                  ; is key ESC ?
         jne       l629d                    ; not ESC
         jmp       l4f24                    ; is ESC - of interrupt of scene

; ------ of stopping of game with key ENTER

l629d:   cmp       ax,1c0dh                 ; is key ENTER ?
         jne       l62b2                    ; not ENTER
         sti
l62a3:   mov       ah,1
         int       16h                      ; test of state keyboard
         mov       cx,64h
l62aa:   loop      l62aa
         jz        l62a3                    ; waiting to press keys
         mov       ah,0
         int       16h                      ; input of character from keyboard
l62b2:   ret

l628a    ENDP

         db        13 dup(0)

; -----------------------------------------------------------------------------
;    display number of life
; -----------------------------------------------------------------------------

l62c0    PROC      NEAR

; ------ of determination colors background for erase free position

         mov       dh,55h                   ; color background blue-green
         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l62cb                    ; displayed ground
         mov       dh,0                     ; color background black

; ------ determination number of life to display

l62cb:   mov       si,10                    ; number of videoline to display
         mov       di,0                     ; pointer in of picture of life
         mov       al,ds:[da76a]            ; number of life
         cmp       al,5                     ; is more than 5 ?
         jb        l62e5                    ; is less than 5 of life

; ------ of limit number of life to 5

         mov       byte ptr ds:[da716],5    ; limit number of life
         mov       byte ptr ds:[da717],0    ; none remains free position
         jmp       short l62f1
         nop

; ------ number of life is less than 5

l62e5:   mov       ds:[da716],al            ; number of life to display
         mov       byte ptr ds:[da717],5    ; total number of positions
         sub       ds:[da717],al            ; number of remaining of positions to erase

; ------ preparation to display of one lines of life

l62f1:   mov       bx,si                    ; number of videoline to display
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address in of video memory
         add       bx,50                    ; initial position to display

; ------ display of remaining of life (1 line)

         mov       dl,ds:[da716]            ; number of life to display
         cmp       dl,0                     ; is some life ?
         je        l6323                    ; none remains none life
l6305:   mov       cx,6                     ; number of byte to of line
l6308:   mov       al,ds:[di+da488]         ; byte from of picture of plane
         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l6315                    ; is displayed ground
         xor       al,55h                   ; otherwise cancel colors of base
l6315:   mov       es:[bx],al               ; save of byte of picture
         inc       di
         inc       bx
         loop      l6308                    ; next byte to in line
         sub       di,6                     ; return of pointer in of picture
         dec       dl                       ; counter of positions to display
         jnz       l6305                    ; display next position

; ------ erase of remaining of positions of life (1 line)

l6323:   cmp       byte ptr ds:[da717],0    ; number of positions to erase
         jz        l633d                    ; none remains none free position
         mov       dl,ds:[da717]            ; number of positions to erase
l632e:   mov       cx,6                     ; length of one position
         mov       al,dh                    ; color of base
l6333:   mov       es:[bx],al               ; erase of base
         inc       bx
         loop      l6333                    ; next byte
         dec       dl                       ; counter of positions to erase
         jnz       l632e                    ; erase next position

; ------ preparation for next of line

l633d:   add       di,6                     ; increase addresses in of picture
         inc       si                       ; counter of lines
         cmp       si,16                    ; is already last line ?
         jne       l62f1                    ; display next lines
         ret

l62c0    ENDP

; -----------------------------------------------------------------------------
;    display score
; -----------------------------------------------------------------------------

l6347    PROC      NEAR

; ------ increase score about flown away of track

         mov       cl,6
         mov       al,ds:[da758]            ; speed of flight
         mov       ah,0
         mov       dl,ds:[da738]            ; counter of increment of fraction score
         mov       dh,0
         add       ax,dx                    ; increase of fraction score
         mov       ds:[da738],al            ; counter of increment of fraction score
         shr       ax,cl                    ; new increment score
         call      l63b2                    ; increase score about AX

; ------ test, whether will be increase number of life (increase score about 2000)

         mov       al,ds:[da773]            ; score - row hundreds
         sub       al,ds:[da746]            ; difference from of last increase
         das
         cmp       al,2
         jb        l6384                    ; not difference 2000

; ------ increase number of life

         mov       al,9                     ; number melody
         call      l680e                    ; sound signalizing
         inc       byte ptr ds:[da76a]      ; number of life
         jnz       l6379                    ; not overflow
         dec       byte ptr ds:[da76a]      ; number of life (of limit)
l6379:   mov       al,ds:[da773]            ; score - row of hundreds
         and       al,0feh                  ; rounding
         mov       ds:[da746],al            ; score at in last adding of life
         call      l62c0                    ; display new number of life

; ------ display score

l6384:   mov       di,0                     ; pointer digits
         mov       si,1                     ; line to display of numbers
l638a:   mov       bx,di
         shl       bx,1
         shl       bx,1
         inc       bx                       ; position digits * 5 = address
         rcr       di,1                     ; pointer / 2
         mov       al,ds:[di+da773]         ; digits to display
         rcl       di,1                     ; return of pointer
         test      di,1                     ; is it odd digits ?
         jnz       l63a6                    ; is it odd digits
         mov       cl,4
         shr       al,cl                    ; rotation digits to position
         jmp       short l63a8
         nop
l63a6:   and       al,0fh                   ; digits to display
l63a8:   call      l63d7                    ; display digits AL (address BX)
         inc       di
         cmp       di,6
         jne       l638a
         ret

l6347    ENDP

; -----------------------------------------------------------------------------
;    increase score about AL
; -----------------------------------------------------------------------------

l63b2    PROC      NEAR

         add       al,ds:[da775]
         daa
         mov       ds:[da775],al
         mov       al,ah
         adc       al,ds:[da774]
         daa
         mov       ds:[da774],al
         mov       al,ds:[da773]
         adc       al,0
         daa
         mov       ds:[da773],al
         mov       al,ds:[da772]            ; achieved score (8 digits BCD)
         adc       al,0
         daa
         mov       ds:[da772],al            ; achieved score (8 digits BCD)
         ret

l63b2    ENDP

; -----------------------------------------------------------------------------
;    display digits AL (address BX)
; -----------------------------------------------------------------------------

l63d7    PROC      NEAR

; ------ storage of register

         push      ax
         push      bx
         push      cx
         push      dx
         push      si
         push      di

; ------ preparation of register

         mov       word ptr ds:[da716],bx   ; address to display digits
         mul       byte ptr ds:[da714]      ; number of byte to digit = address
         mov       di,ax                    ; address digits
         mov       dl,20                    ; number of lines to display digits

; ------ display digits

l63e9:   mov       bx,si                    ; line to display digits
         shl       bx,1
         mov       bx,ds:[bx+da4b0]         ; address of videoline
         add       bx,word ptr ds:[da716]   ; + offset digits
         mov       cx,4                     ; number of byte to of line
l63f8:   mov       al,ds:[di+daa70]
         test      byte ptr ds:[da769],2    ; displayed ground ?
         jz        l6405                    ; is displayed ground
         xor       al,55h                   ; cancel colors background
l6405:   mov       es:[bx],al
         inc       di
         inc       bx
         loop      l63f8
         inc       si
         dec       dl                       ; counter of lines
         jnz       l63e9                    ; next line

; ------ return of register

         pop       di
         pop       si
         pop       dx
         pop       cx
         pop       bx
         pop       ax
         ret

l63d7    ENDP

; -----------------------------------------------------------------------------
;    handling of hit of enemy with shots
; -----------------------------------------------------------------------------
;þ
l6418    PROC      NEAR

; ------ finding definition shots

         mov       si,0                     ; pointer in table of object
l641b:   cmp       byte ptr ds:[si+da688],5 ; type of object = shot ?
         je        l642f                    ; found shot
l6422:   add       si,8                     ; address next of object
         cmp       si,8*MAXOBJ              ; are already all objects ?
         jne       l641b                    ; are not - next object
         jmp       l64f2                    ; are already all objects
l642e:   ret

; ------ storage coordinates shots

l642f:   mov       ax,si                    ; definition shots
         mov       ds:[da735],al            ; storage of offset definition shots
         mov       al,ds:[si+da688+1]       ; position shots X
         mov       ds:[da728],al            ; position shots X (=position of picture)
         mov       al,ds:[si+da688+2]       ; coordinates shots Y
         sub       al,ds:[da76d]            ; center shots Y
         mov       ds:[da729],al            ; coordinates shots Y (=row picture.)

; ------ storage of dimensions shots

         call      l66a3                    ; storage of dimensions test. of object SI
         mov       al,ds:[da721]            ; height of tested of object Y
         add       al,ds:[da76d]            ; center shots in of direction Y
         mov       ds:[da726],al            ; dimension shots Y
         mov       al,ds:[da722]            ; width of tested of object X
         mov       ds:[da727],al            ; dimension shots X

; ------ finding enemy in definition in table

         mov       si,0                     ; offset in table of object
l645c:   mov       al,ds:[si+da688]         ; type of object
         cmp       al,2                     ; is disk ?
         je        l6486                    ; is disk
         cmp       al,3                     ; is big UFO ?
         je        l6486                    ; is big UFO
         cmp       al,6                     ; is space ship ?
         je        l647e                    ; is space ship
l646c:   add       si,8                     ; address next of object
         cmp       si,8*MAXOBJ              ; are already all objects ?
         jne       l645c                    ; are not all - next object

; ------ preparation for next shot

l6475:   mov       al,ds:[da735]            ; offset definition shots
         mov       ah,0
         mov       si,ax                    ; offset definition shots
         jmp       short l6422              ; test next shots

; ------ space ship - test of hit with shot

l647e:   call      l6660                    ; test of hit of ship with shot
         jnc       l646c                    ; not hit - next object
         jmp       l65d6                    ; hit of ship

; ------ disk (small UFO), big UFO - test of hit with shot

l6486:   call      l6660                    ; test of hit of object with shot
         jnc       l646c                    ; not hit - next object

; ------ increase score about hit object (disk or UFO)

         mov       ah,ds:[si+da688]         ; type of object
         mov       al,0
         call      l63b2                    ; increase score about AX (about object)

; ------ generation of movement - explosion

         mov       byte ptr ds:[si+da688+6],0
         mov       al,7                     ; movement - explosion of disk, UFO
         call      l614a                    ; insertion of object to of table of action

; ------ cancel definition shots

         mov       al,ds:[da735]            ; offset definition shots
         mov       ah,0
         mov       si,ax                    ; offset definition shots
         mov       byte ptr ds:[si+da688+6],0

; ------ of enabling generation next of disk

         mov       al,8
         call      l614a                    ; insertion of object to of table of action
         test      byte ptr ds:[da769],4    ; is only one group UFO ?
         jz        l64c5                    ; not only one group UFO
         cmp       byte ptr ds:[da763],1    ; number of remaining of gates to passing
         jne       l64c5                    ; is still more UFO to hit by fire
         and       byte ptr ds:[da769],0f7h ; enabling generation next of disk
         jmp       short l64d5
         nop

; ------ hit of disk - of decrease number of remaining of disk to shot down

l64c5:   cmp       byte ptr ds:[da739],0    ; pass itself with gates ?
         jne       l64d5                    ; pass itself with gates
         dec       byte ptr ds:[da763]      ; number of remaining of gates to passing
         jz        l64dc                    ; none remains none disk to
         call      l5db0                    ; display number of remaining of gates
l64d5:   mov       al,0                     ; number melody
         call      l680e                    ; sound signalizing = hit of disk
         jmp       short l6475

l6418    ENDP

; -----------------------------------------------------------------------------
;    next scene (of passing with all with gates)
; -----------------------------------------------------------------------------

l64dc    PROC      NEAR

         inc       byte ptr ds:[da76b]      ; increase of numbers of scene
         mov       byte ptr ds:[da73f],0ffh ; 0FFh=displays itself intro of scene; 0=not
         inc       byte ptr ds:[da73e]      ; number of scene and subscene in BCD of shape
         nop
         nop
         nop
         jmp       l5953

l64dc    ENDP

l64ef:   ret

l64f0:   nop
         ret

; -----------------------------------------------------------------------------
;    test crash of rocket with of enemy
; -----------------------------------------------------------------------------

l64f2    PROC      NEAR

; ------

         mov       al,ds:[da759]            ; position of plane horizontally X
         mov       ds:[da728],al
         mov       al,ds:[da75a]            ; position of plane vertically Y
         mov       ds:[da729],al
         mov       byte ptr ds:[da726],0fh
         mov       byte ptr ds:[da727],1ah
         mov       si,0
l650b:   cmp       byte ptr ds:[si+da688+3],0 ; size of object
         jz        l651c
l6512:   add       si,8
         cmp       si,80h
         jne       l650b
         ret

l651c:   mov       al,ds:[si+da688]         ; type of object
         cmp       al,0
         je        l6512
         cmp       al,5
         je        l6512
         cmp       al,7
         je        l6512
         cmp       al,9
         je        l6512

l6530:   call      l6660                    ; test collisions of two of object
         jnc       l6512
         mov       byte ptr ds:[si+da688+5],0
         mov       cx,10h
         mov       si,0
l6540:   cmp       byte ptr ds:[si+da688],1 ; type of object
         jne       l654c
         mov       byte ptr ds:[si+da688+5],0
l654c:   add       si,8
         loop      l6540

; ====== explosion of plane (here itself jumps difficult if occurs fuel)

l6551:   call      l5b80
         mov       di,7
         mov       si,0
         call      l5f14                    ; insert of object to of table of object
         jc        l6551

; ------ destruction rocket with collision with by enemy

         mov       al,ds:[da759]            ; position of plane horizontally X
         mov       ds:[si+da688+1],al         ; position of object X
         mov       al,ds:[da75a]            ; position of plane vertically Y
         mov       ds:[si+da688+2],al         ; coordinates of object Y
         mov       al,9
         call      l614a                    ; insertion of object to of table of action
         mov       byte ptr ds:[da755],0    ; shift of base at of shift of rocket
         mov       byte ptr ds:[da758],0    ; speed of flight (30 until 120)
         mov       byte ptr ds:[da739],3ah  ; number of step at of explosion of rocket
         mov       al,2
         call      l680e                    ; sound indication

; ------ display new number of life and score

         dec       byte ptr ds:[da76a]      ; number of life
         call      l62c0                    ; display number of life
         call      l50af                    ; erase of plane itself with shadow
         call      l6347                    ; display score

; ------ cycle of explosion of rocket

l6593:   call      l5b80                    ; display of all of object
         call      l67d0                    ; handling of game melody
         call      l5195                    ; handling of shift ground
         mov       cx,15000
l659f:   loop      l659f                    ; delay
         dec       byte ptr ds:[da739]      ; counter of step of explosion of rocket
         jnz       l6593                    ; next step

; ------ test, whether were already all lives

         cmp       byte ptr ds:[da76a],0    ; number of life
         je        l65d2                    ; all lives - end of game

; ------ test, whether remaining still some fuel

         mov       al,ds:[da74c]            ; stock of fuel - byte 0
         or        al,ds:[da74d]            ; stock of fuel - byte 1
         or        al,ds:[da74e]            ; stock of fuel - byte 2
         jne       l65c9                    ; remains some fuel

; ------ fuel occurred - of start new subscene (scene remains)

         and       byte ptr ds:[da76b],0fch ; number of scene
         and       byte ptr ds:[da73e],0f0h ; number of scene and subscene in BCD of shape
         jmp       l5953
l65c8:   ret

l65c9:   mov       byte ptr ds:[da73f],0    ; 0FFh=displays itself intro of scene; 0=not
         jmp       l5999
l65d1:   ret

l65d2:   jmp       l4f24
l65d5:   ret

l64f2    ENDP

; -----------------------------------------------------------------------------
;        hit space of ship with shot
; -----------------------------------------------------------------------------

l65d6    PROC      NEAR

         test      byte ptr ds:[si+da688+7],10h
         jnz       l6600
         mov       al,ds:[si+da688+3]         ; size of object
         mov       ah,0
         mov       di,ax
         cmp       di,6
         jae       l6600

         mov       al,ds:[di+db1be]
         add       al,ds:[si+da688+1]         ; position of object X
         sub       al,ds:[da728]
         jnc       l65fc

         xor       al,0ffh
         add       al,1
l65fc:   cmp       al,4
         jc        l6628

l6600:   mov       al,ds:[da735]
         mov       ah,0
         mov       si,ax
         mov       byte ptr ds:[si+da688+6],0
         mov       byte ptr ds:[si+da688+5],18h
         call      l6160                    ; generator up
         and       al,7                     ; 0 until 7
         add       al,31                    ; 31 until 38
         call      l614a                    ; insertion of object to of table of action
         or        byte ptr ds:[si+da688+7],10h
         mov       al,5
         call      l680e                    ; sound signalizing
         jmp       l6475

l6628:   call      l66d6                    ; explosion enemy space of ship

; ------ increase of numbers of scene

l662b:   mov       byte ptr ds:[da73f],0ffh ; 0FFh=displays itself intro of scene; 0=not
         mov       al,ds:[da73e]            ; number of scene and subscene in BCD of shape
         and       al,0f0h
         add       al,10h
         cmp       al,0a0h
         jne       l663d
         mov       al,0
l663d:   mov       ds:[da73e],al            ; number of scene and subscene in BCD of shape

; ------ delay

         mov       cx,03e8h
         mov       al,0
l6645:   dec       al
         jne       l6645
         loop      l6645
         nop
         nop

; ------ increase score

         mov       si,14h                   ; number increase score for scene
l6650:   mov       ax,1000h                 ; score for next scene
         call      l63b2                    ; increase score about AX
         dec       si
         jnz       l6650
         inc       byte ptr ds:[da76b]      ; number of scene
         jmp       l5953                    ; START new of scene

l65d6    ENDP

; -----------------------------------------------------------------------------
;        test collisions of two of object
; -----------------------------------------------------------------------------

l6660    PROC      NEAR

; ------ control of distance of two of object Y

         call      l66a3                    ; storage of dimensions test. of object SI
         mov       al,ds:[si+da688+2]       ; coordinates of object Y
         clc
         sbb       al,ds:[da729]            ; deviation from coordinates Y
         jnc       l667b                    ; deviation is positive
         xor       al,0ffh
         add       al,1                     ; negation of deviation
         cmp       al,ds:[da721]            ; control of distance of object Y
         jae       l66a1                    ; object is too much far
         jmp       short l6681
         nop
l667b:   cmp       al,ds:[da726]            ; control of distance
         jae       l66a1                    ; object is too much far

; ------ control of distance of two of object X

l6681:   mov       al,ds:[si+da688+1]       ; position of object X
         clc
         sbb       al,ds:[da728]            ; deviation from coordinates X
         jnc       l6699                    ; deviation positive
         xor       al,0ffh
         add       al,1                     ; negation of deviation
         cmp       al,ds:[da722]            ;
         jae       l66a1
         jmp       short l669f
         nop
l6699:   cmp       al,ds:[da727]
         jae       l66a1
l669f:   stc
         ret
l66a1:   clc
         ret

l6660    ENDP

; -----------------------------------------------------------------------------
;        storage of dimensions of tested of object SI
; -----------------------------------------------------------------------------

l66a3    PROC      NEAR

; ------ address definition of object in table of picture

         mov       al,ds:[si+da688]         ; type of object
         mov       ah,0
         mul       byte ptr ds:[da715]      ; * max. number of phase to object
         add       al,ds:[si+da688+3]       ; size of object = offset of object
         mov       bx,ax                    ; offset of object
         mov       cl,3                     ; number by rotation
         shl       bx,cl                    ; offset * 8 = offset in table

; ------ storage of dimensions of object

         mov       al,byte ptr ds:[bx+d0030] ; height of object Y
         mov       ds:[da721],al            ; height of tested of object Y
         cmp       byte ptr ds:[bx+d0030+1],2 ; is minimal width of object 2 ?
         ja        l66ca                    ; width of object is OK
         mov       al,1                     ; limit of width of object to 1
         jmp       short l66d0
         nop
l66ca:   mov       al,byte ptr ds:[bx+d0030+1] ; width of tested of object
         sub       al,2                     ;
l66d0:   shl       al,1                     ; width of object * 2
         mov       ds:[da722],al            ; width of tested of object X
         ret

l66a3    ENDP

; -----------------------------------------------------------------------------
;    explosion enemy space of ship
; -----------------------------------------------------------------------------

l66d6    PROC      NEAR

         mov       al,10
         call      l680e                    ; sound indication
         mov       di,si
         call      l5f51                    ; preparation to display of object
         mov       al,ds:[da732]            ; number of picture to display
         mov       ds:[db1c7],al            ; number of picture to display
         mov       al,ds:[da733]            ; position X to display of picture
         mov       ds:[db1c8],al            ; position X to display of picture
         mov       al,ds:[da734]            ; number lines Y to display of picture
         mov       ds:[db1c9],al            ; number lines Y to display pictures
         mov       byte ptr ds:[da758],56   ; speed of flight (30 until 120)
         mov       byte ptr ds:[da73b],15   ; number of explosion to generation
         mov       byte ptr ds:[si+da688],0 ; cancel of object space of ship

; ------ storage of parameter of object

         mov       ah,0
         mov       al,ds:[si+da688+3]         ; size of object
         mov       di,ax
         mov       al,ds:[si+da688+1]         ; position of object X
         add       al,ds:[di+db1be]
         mov       ds:[da73c],al
         mov       al,ds:[si+da688+2]         ; coordinates of object Y
         mov       ds:[da73d],al

; ------ generation of object - explosion

l671b:   mov       di,7                     ; object = explosion
         call      l5f14                    ; insert of object to of table of object
         jc        l6762

; ------ parameters of explosion

         mov       byte ptr ds:[si+da688+5],20h
         mov       al,ds:[da73c]            ; position X
         mov       ds:[si+da688+1],al         ; position of object X
         mov       al,ds:[da73d]            ; position Y
         mov       ds:[si+da688+2],al         ; coordinates of object Y
         mov       byte ptr ds:[si+da688+3],3 ; size of object

         mov       al,7
         call      l614a                    ; insertion of object to of table of action
         dec       byte ptr ds:[da73b]
         jz        l677b
         mov       al,10h
         sub       al,ds:[da73b]
         shl       al,1
         mov       ah,0
         mov       di,ax
         mov       al,ds:[di+db19e]
         add       ds:[da73c],al
         mov       al,ds:[di+db19f]
         add       ds:[da73d],al

; ------ cyclic handling of explosion

l6762:   call      l5b80                    ; handling of all of object
         call      l67d0                    ; handling of game melody
         call      l6190                    ; input from keyboard or of joystick
         call      l500d                    ; control of movement of plane

; ------ delay

         mov       cx,14h
         mov       al,0
l6773:   dec       al
         jnz       l6773
         loop      l6773
         jmp       short l671b              ; next handling of explosion

; ------ end of explosion

l677b:   mov       al,0bh
         call      l680e                    ; sound indication
         mov       al,ds:[db1c7]
         mov       ds:[da732],al            ; number of picture to display
         mov       al,ds:[db1c8]
         mov       ds:[da733],al
         mov       al,ds:[db1c9]
         mov       ds:[da734],al            ; number lines to display of picture
         call      l5287                    ; erase space of ship

; ------ waiting, until will be all objects cancelled

l6795:   mov       si,0
l6798:   cmp       byte ptr ds:[si+da688],0
         jnz       l67a9
         add       si,8
         cmp       si,80h
         jne       l6798
         ret                                ; all objects already cancelled

; ------ delay

l67a9:   mov       cx,14h
         mov       al,0
l67ae:   dec       al
         jnz       l67ae
         loop      l67ae

; ------ handling of object

         call      l5b80                    ; handling of all of object
         call      l67d0                    ; handling of game melody
         call      l6190                    ; input from keyboard or of joystick
         call      l500d                    ; control of movement of plane
         jmp       short l6795              ; test next of object

l66d6    ENDP

         db        14 dup(0)

; -----------------------------------------------------------------------------
;    handling of game melody
; -----------------------------------------------------------------------------

l67d0    PROC      NEAR

; ------ storage of register

         push      bx
         push      cx

; ------ reading of length of tone

         cmp       word ptr ds:[dc064],0    ; is end of tone ?
         je        l680b                    ; is end of tone
         dec       word ptr ds:[dc064]      ; counter of length of tone
         jnz       l680b

; ------ of setting frequency new of tone

         mov       bx,ds:[dc060]            ; pointer melody
         mov       ax,ds:[bx]               ; frequency of tone
         out       [42h],al
         mov       al,ah
         out       [42h],al

; ------ of setting of length of tone

         mov       ax,ds:[bx+2]             ; length of tone
         mov       ds:[dc064],ax            ; counter of length of tone (0=end)

; ------ shift of pointer melody

         add       bx,4                     ; increase addresses
         mov       ds:[dc060],bx            ; new address
         cmp       word ptr ds:[dc064],0    ; is end melody ?
         jne       l680b                    ; not still end melody

; ------ of turning off of sound of generator

         mov       word ptr ds:[dc062],0    ; priority = none melody
         in        al,[61h]
         and       al,0fch                  ; turning off sound. of generator
         out       [61h],al

; ------ return of register

l680b:   pop       cx
         pop       bx
         ret

l67d0    ENDP

; -----------------------------------------------------------------------------
;    Of turning on melody
; -----------------------------------------------------------------------------
; Input: AL=number melody
;                 0=hit of disk
;                 1=firing
;                 2=explosion of rocket (of plane)
;                 3=generated bomb
;                 4=generated bomb gates
;                 5=explosion
;                 6=occurs fuel
;                 7=explosion of enemy
;                 8=passing by gate
;                 9=next life at increase score about 2000
;                10=explosion enemy space of ship
;                11=end of explosion enemy space of ship
; -----------------------------------------------------------------------------
;þ
l680e    PROC      NEAR

; ------ storage of register

         push      bx
         push      cx

; ------ address requested melody

         mov       ah,0
         shl       ax,1                     ; number melody * 2
         mov       bx,ax                    ; offset addresses melody
         mov       bx,ds:[bx+dc066]         ; address melody

; ------ determination priorities melody

         mov       ax,ds:[bx]               ; priority requested melody
         cmp       ax,ds:[dc062]            ; has higher priority ?
         jb        l6842                    ; has lower priority - ignores itself

; ------ of turning on of sound of input

         in        al,[61h]
         or        al,3                     ; turning on of sound of input
         out       [61h],al

; ------ of setting frequency of first of tone

         mov       al,0b6h
         out       [43h],al                 ; control word of small
         mov       ax,ds:[bx+2]             ; separating constant
         out       [42h],al
         mov       al,ah
         out       [42h],al                 ; setting frequency

; ------ of setting of length of tone

         mov       ax,ds:[bx+4]             ; length of first of tone
         mov       ds:[dc064],ax            ; length of tone

; ------ of setting of pointer melody (address)

         add       bx,6                     ; address next of tone
         mov       ds:[dc060],bx            ; address next of tone

; ------ return of register

l6842:   pop       cx
         pop       bx
         ret

l680e    ENDP

         db        11 dup(0)

; -----------------------------------------------------------------------------
;    calibration of joystick
; -----------------------------------------------------------------------------

l6850    PROC      NEAR

; ------ display challenges to of setting of joystick to middle positions

         call      l59fe                    ; erase of video memory
         mov       si,offset dc380          ; text "Joystick Calibration"
         call      l5a61                    ; display of text
         mov       si,offset dc397          ; text "Adjust ..."
         call      l5a61                    ; display of text
         mov       si,offset dc3be          ; text "and press ..."
         call      l5a61                    ; display of text

; ------ waiting to press buttons of joystick

         mov       dx,201h                  ; port of joystick
         out       dx,al
l6869:   in        al,dx                    ; reading of state of joystick
         and       al,30h
         cmp       al,30h                   ; is something pressed ?
         je        l6869                    ; waiting to press buttons

; ------ waiting to of enabling of buttons of joystick

         mov       dx,201h                  ; port of joystick
         cli
         out       dx,al
l6875:   in        al,dx                    ; reading of state of joystick
         and       al,3
         cmp       al,3                     ; is something pressed ?
         jne       l6875                    ; waiting to of enabling of buttons

; ------ measurement of length of pulse X

         mov       ah,0                     ; flag of end calibration
         mov       cx,0ffh                  ; maximal period measurement
l6881:   in        al,dx                    ; reading of state of joystick
         or        al,ah                    ; masking by end measurement
         test      al,1                     ; is achieved of end of pulse X ?
         jnz       l6894                    ; not still end of pulse X
         mov       ds:[da716],cl            ; aimed period X
         or        ah,1                     ; flag of end measurement X
         cmp       ah,3                     ; is already end measurement ?
         jz        l68a6                    ; is end measurement

; ------ measurement of length of pulse Y

l6894:   test      al,2                     ; is achieved of end of pulse Y ?
         jnz       l68a4                    ; not end of pulse Y
         mov       ds:[da717],cl            ; aimed period Y
         or        ah,2                     ; flag of end measurement Y
         cmp       ah,3                     ; is already end measurement ?
         jz        l68a6                    ; is already end measurement
l68a4:   loop      l6881                    ; next measurement

; ------ of initialization of edge of positions of joystick X

l68a6:   mov       al,ds:[da716]            ; aimed period X
         mov       ds:[dc3db],al            ; right position of joystick
         mov       ds:[dc3dc],al            ; left position of joystick
         mov       ah,0
         div       byte ptr ds:[dc3dd]      ; calculation of deviation of joystick
         add       ds:[dc3dc],al            ; left position of joystick
         sub       ds:[dc3db],al            ; right position of joystick

; ------ of initialization of edge of positions of joystick Y

         mov       al,ds:[da717]            ; aimed period Y
         mov       ds:[dc3d9],al            ; top position of joystick
         mov       ds:[dc3da],al            ; bottom position of joystick
         mov       ah,0
         div       byte ptr ds:[dc3dd]      ; calculation of deviation of joystick
         add       ds:[dc3d9],al            ; top position of joystick
         sub       ds:[dc3da],al            ; bottom position of joystick

; ------ again erase of video memory

         call      l59fe                    ; erase of video memory
         ret

l6850    ENDP

CodeEnd  label     byte                     ; end of program of segment

Code     ENDS

; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°
;
;              data segment - forgotten copy (is not used itself)
;
; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°

Data2    SEGMENT   PARA

Data2Str label     byte

.XLIST

db 05Ah,000h,05Ah,000h,04Eh,000h,0E0h,0C3h,058h,0C4h,034h,0C5h,022h,000h,01Eh,000h ;0000
db 014h,000h,00Ch,000h,016h,000h,028h,000h,00Eh,010h,004h,04Ch,04Fh,057h,020h,046h ;0010
db 055h,045h,04Ch,0FFh,055h,0AAh,0FFh,0FFh,000h,000h,000h,000h,000h,000h,000h,000h ;0020
db 00Fh,00Fh,000h,000h,0E1h,000h,000h,000h,00Fh,00Fh,0C2h,001h,0A3h,002h,000h,000h ;0030
db 00Fh,00Fh,084h,003h,065h,004h,000h,000h,005h,00Fh,046h,005h,091h,005h,000h,000h ;0040
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;0050
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;0060
db 000h,000h,000h,000h,000h,000h,000h,000h,028h,007h,0DCh,005h,033h,009h,000h,000h ;0070
db 020h,006h,0F4h,006h,04Bh,00Ah,000h,000h,01Ah,005h,0B4h,007h,00Bh,00Bh,000h,000h ;0080
db 016h,005h,036h,008h,08Dh,00Bh,000h,000h,00Fh,004h,0A4h,008h,0FBh,00Bh,000h,000h ;0090
db 00Dh,003h,0E0h,008h,037h,00Ch,000h,000h,009h,003h,007h,009h,05Eh,00Ch,000h,000h ;00A0
db 005h,003h,022h,009h,079h,00Ch,000h,000h,001h,002h,031h,009h,088h,00Ch,000h,000h ;00B0
db 010h,00Bh,08Ah,00Ch,09Ah,00Eh,000h,000h,00Dh,009h,03Ah,00Dh,04Ah,00Fh,000h,000h ;00C0
db 00Ah,007h,0AFh,00Dh,0BFh,00Fh,000h,000h,007h,006h,0F5h,00Dh,005h,010h,000h,000h ;00D0
db 005h,004h,01Fh,00Eh,02Fh,010h,000h,000h,004h,003h,033h,00Eh,043h,010h,000h,000h ;00E0
db 003h,003h,03Fh,00Eh,04Fh,010h,000h,000h,002h,002h,048h,00Eh,058h,010h,000h,000h ;00F0
db 001h,001h,04Ch,00Eh,05Ch,010h,000h,000h,02Eh,009h,0E6h,025h,05Bh,02Ah,000h,000h ;0100
db 018h,006h,084h,027h,0F9h,02Bh,000h,000h,015h,005h,014h,028h,089h,02Ch,000h,000h ;0110
db 011h,005h,07Dh,028h,0F2h,02Ch,000h,000h,00Dh,004h,0D2h,028h,047h,02Dh,000h,000h ;0120
db 00Ch,003h,006h,029h,07Bh,02Dh,000h,000h,008h,003h,02Ah,029h,09Fh,02Dh,000h,000h ;0130
db 005h,002h,042h,029h,0B7h,02Dh,000h,000h,004h,002h,04Ch,029h,0C1h,02Dh,000h,000h ;0140
db 00Dh,006h,054h,029h,0C9h,02Dh,000h,000h,00Bh,005h,0A2h,029h,017h,02Eh,000h,000h ;0150
db 009h,005h,0D9h,029h,04Eh,02Eh,000h,000h,007h,004h,006h,02Ah,07Bh,02Eh,000h,000h ;0160
db 007h,004h,022h,02Ah,097h,02Eh,000h,000h,005h,003h,03Eh,02Ah,0B3h,02Eh,000h,000h ;0170
db 003h,002h,04Dh,02Ah,0C2h,02Eh,000h,000h,003h,002h,053h,02Ah,0C8h,02Eh,000h,000h ;0180
db 001h,002h,059h,02Ah,0CEh,02Eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;0190
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;01A0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;01B0
db 005h,007h,04Dh,00Eh,05Dh,010h,000h,000h,003h,007h,070h,00Eh,080h,010h,000h,000h ;01C0
db 002h,007h,085h,00Eh,095h,010h,000h,000h,001h,007h,093h,00Eh,0A3h,010h,000h,000h ;01D0
db 029h,01Bh,0FCh,035h,008h,046h,000h,000h,029h,01Bh,0FCh,035h,008h,046h,000h,000h ;01E0
db 01Fh,015h,04Fh,03Ah,05Bh,04Ah,000h,000h,015h,00Eh,0DAh,03Ch,0E6h,04Ch,000h,000h ;01F0
db 00Ch,008h,000h,03Eh,00Ch,04Eh,000h,000h,008h,007h,060h,03Eh,06Ch,04Eh,000h,000h ;0200
db 006h,006h,098h,03Eh,0A4h,04Eh,000h,000h,004h,005h,0BCh,03Eh,0C8h,04Eh,000h,000h ;0210
db 003h,004h,0D0h,03Eh,0DCh,04Eh,000h,000h,030h,01Bh,0AAh,010h,048h,01Bh,000h,000h ;0220
db 020h,015h,0BAh,015h,058h,020h,000h,000h,018h,00Fh,05Ah,018h,0F8h,022h,000h,000h ;0230
db 010h,009h,0C2h,019h,060h,024h,000h,000h,00Eh,007h,052h,01Ah,0F0h,024h,000h,000h ;0240
db 00Ch,006h,0B4h,01Ah,052h,025h,000h,000h,008h,005h,0FCh,01Ah,09Ah,025h,000h,000h ;0250
db 006h,004h,024h,01Bh,0C2h,025h,000h,000h,004h,003h,03Ch,01Bh,0DAh,025h,000h,000h ;0260
db 00Dh,006h,054h,029h,0C9h,02Dh,000h,000h,00Bh,005h,0A2h,029h,017h,02Eh,000h,000h ;0270
db 009h,005h,0D9h,029h,04Eh,02Eh,000h,000h,007h,004h,006h,02Ah,07Bh,02Eh,000h,000h ;0280
db 007h,004h,022h,02Ah,097h,02Eh,000h,000h,005h,003h,03Eh,02Ah,0B3h,02Eh,000h,000h ;0290
db 003h,002h,04Dh,02Ah,0C2h,02Eh,000h,000h,003h,002h,053h,02Ah,0C8h,02Eh,000h,000h ;02A0
db 001h,002h,059h,02Ah,0CEh,02Eh,000h,000h,003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h ;02B0
db 003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h,003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h ;02C0
db 003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h,003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h ;02D0
db 003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h,003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h ;02E0
db 003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h,003h,002h,0E8h,04Eh,0EEh,04Eh,000h,000h ;02F0
db 000h,000h,000h,000h,000h,000h,000h,000h,015h,040h,000h,000h,000h,000h,000h,000h ;0300
db 000h,000h,000h,000h,001h,055h,055h,040h,000h,000h,000h,000h,000h,000h,000h,000h ;0310
db 000h,000h,001h,054h,001h,040h,000h,000h,001h,040h,000h,000h,000h,000h,000h,000h ;0320
db 000h,000h,000h,001h,040h,000h,000h,014h,000h,000h,000h,000h,000h,000h,001h,040h ;0330
db 000h,000h,001h,040h,000h,001h,040h,000h,000h,000h,000h,000h,000h,000h,014h,000h ;0340
db 000h,003h,0D4h,001h,057h,0C0h,000h,000h,000h,000h,000h,000h,000h,001h,040h,000h ;0350
db 003h,0D7h,0FFh,0D4h,000h,000h,000h,000h,000h,000h,000h,000h,003h,0D5h,040h,017h ;0360
db 0FFh,0D7h,0FCh,000h,000h,000h,055h,000h,000h,000h,000h,000h,017h,0FFh,0D5h,056h ;0370
db 0AAh,0BFh,0D5h,055h,055h,000h,000h,000h,000h,000h,000h,03Fh,0D7h,0FFh,0D6h,0AAh ;0380
db 097h,0D5h,054h,000h,000h,000h,000h,000h,000h,017h,0FEh,0AAh,095h,056h,0AAh,0BFh ;0390
db 0D4h,000h,000h,000h,000h,000h,000h,015h,057h,0D6h,0AAh,097h,0FFh,0D7h,0FCh,000h ;03A0
db 000h,000h,000h,000h,000h,055h,055h,057h,0FEh,0AAh,095h,043h,0FFh,0C0h,000h,000h ;03B0
db 000h,000h,000h,055h,000h,000h,000h,03Fh,0D7h,0FCh,000h,000h,000h,000h,000h,000h ;03C0
db 000h,000h,000h,000h,000h,000h,003h,0FFh,0C0h,000h,000h,000h,000h,000h,000h,000h ;03D0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,054h,000h,000h,000h,000h,000h ;03E0
db 000h,000h,000h,000h,000h,000h,015h,055h,054h,000h,000h,000h,000h,000h,000h,000h ;03F0
db 000h,000h,000h,000h,015h,040h,014h,000h,000h,000h,014h,000h,000h,000h,000h,000h ;0400
db 000h,000h,000h,000h,000h,014h,000h,000h,001h,040h,000h,000h,000h,000h,000h,000h ;0410
db 014h,000h,000h,000h,014h,000h,000h,014h,000h,000h,000h,000h,000h,000h,000h,001h ;0420
db 040h,000h,000h,03Dh,040h,015h,07Ch,000h,000h,000h,000h,000h,000h,000h,000h,014h ;0430
db 000h,000h,03Dh,07Fh,0FDh,040h,000h,000h,000h,000h,000h,000h,000h,000h,03Dh,054h ;0440
db 001h,07Fh,0FDh,07Fh,0C0h,000h,000h,005h,050h,000h,000h,000h,000h,001h,07Fh,0FDh ;0450
db 055h,06Ah,0ABh,0FDh,055h,055h,050h,000h,000h,000h,000h,000h,003h,0FDh,07Fh,0FDh ;0460
db 06Ah,0A9h,07Dh,055h,040h,000h,000h,000h,000h,000h,001h,07Fh,0EAh,0A9h,055h,06Ah ;0470
db 0ABh,0FDh,040h,000h,000h,000h,000h,000h,001h,055h,07Dh,06Ah,0A9h,07Fh,0FDh,07Fh ;0480
db 0C0h,000h,000h,000h,000h,000h,005h,055h,055h,07Fh,0EAh,0A9h,054h,03Fh,0FCh,000h ;0490
db 000h,000h,000h,000h,005h,050h,000h,000h,003h,0FDh,07Fh,0C0h,000h,000h,000h,000h ;04A0
db 000h,000h,000h,000h,000h,000h,000h,000h,03Fh,0FCh,000h,000h,000h,000h,000h,000h ;04B0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;04C0
db 000h,000h,000h,000h,000h,001h,055h,055h,055h,055h,040h,000h,000h,000h,000h,000h ;04D0
db 000h,000h,000h,000h,000h,000h,001h,040h,000h,000h,000h,000h,000h,000h,000h,000h ;04E0
db 000h,001h,040h,000h,000h,001h,040h,000h,000h,001h,040h,000h,000h,000h,000h,000h ;04F0
db 000h,014h,000h,000h,001h,040h,000h,000h,014h,000h,000h,000h,000h,000h,000h,000h ;0500
db 001h,040h,000h,003h,0C0h,000h,001h,040h,000h,000h,000h,000h,000h,000h,000h,003h ;0510
db 0D5h,041h,053h,0C5h,041h,057h,0C0h,000h,000h,000h,000h,000h,000h,000h,000h,017h ;0520
db 0FFh,0D7h,0D7h,0FFh,0D4h,000h,000h,000h,000h,000h,000h,000h,000h,001h,07Fh,0D7h ;0530
db 0FFh,0FFh,0D7h,0FDh,040h,000h,000h,000h,000h,000h,000h,001h,057h,0FEh,0AAh,0BFh ;0540
db 0FEh,0AAh,0BFh,0D5h,040h,000h,000h,000h,055h,055h,055h,057h,0D6h,0AAh,097h,0D6h ;0550
db 0AAh,097h,0D5h,055h,055h,055h,000h,000h,000h,055h,057h,0FEh,0AAh,0BFh,0FEh,0AAh ;0560
db 0BFh,0D5h,055h,000h,000h,000h,000h,000h,000h,000h,03Fh,0D7h,0FFh,0FFh,0D7h,0FCh ;0570
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,0FFh,0C0h,003h,0FFh,0C0h,000h ;0580
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;0590
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;05A0
db 000h,000h,000h,000h,000h,000h,000h,015h,055h,055h,055h,054h,000h,000h,000h,000h ;05B0
db 000h,000h,000h,000h,000h,000h,000h,000h,014h,000h,000h,000h,000h,000h,000h,000h ;05C0
db 0A6h,08Bh,0D8h,0B1h,003h,0D3h,0E3h,08Ah,087h,030h,000h,0A2h,021h,0A7h,080h,0BFh ;05D0
db 031h,000h,002h,077h,005h,0B0h,001h,0EBh,007h,090h,08Ah,087h,031h,000h,02Ch,002h ;05E0
db 0D0h,0E0h,0A2h,022h,0A7h,0C3h,0B0h,00Ah,0E8h,033h,001h,08Bh,0FEh,0E8h,071h,0F8h ;05F0
db 0A0h,032h,0A7h,0A2h,0C7h,0B1h,0A0h,033h,0A7h,0A2h,0C8h,0B1h,0A0h,034h,0A7h,0A2h ;0600
db 0C9h,0B1h,0C6h,006h,058h,0A7h,038h,0C6h,006h,03Bh,0A7h,00Fh,0C6h,084h,088h,0A6h ;0610
db 000h,0B4h,000h,08Ah,084h,08Bh,0A6h,08Bh,0F8h,08Ah,084h,089h,0A6h,002h,085h,0BEh ;0620
db 0B1h,0A2h,03Ch,0A7h,08Ah,084h,08Ah,0A6h,0A2h,03Dh,0A7h,0BFh,007h,000h,0E8h,0F3h ;0630
db 0F7h,072h,03Fh,0C6h,084h,08Dh,0A6h,020h,0A0h,03Ch,0A7h,088h,084h,089h,0A6h,0A0h ;0640
db 03Dh,0A7h,088h,084h,08Ah,0A6h,0C6h,084h,08Bh,0A6h,003h,0B0h,007h,0E8h,00Ah,0FAh ;0650
db 0FEh,00Eh,03Bh,0A7h,074h,035h,0B0h,010h,02Ah,006h,03Bh,0A7h,0D0h,0E0h,0B4h,000h ;0660
db 08Bh,0F8h,08Ah,085h,09Eh,0B1h,000h,006h,03Ch,0A7h,08Ah,085h,09Fh,0B1h,000h,006h ;0670
db 03Dh,0A7h,0E8h,01Bh,0F4h,0E8h,068h,000h,0E8h,025h,0FAh,0E8h,09Fh,0E8h,0B9h,014h ;0680
db 000h,0B0h,000h,0FEh,0C8h,075h,0FCh,0E2h,0FAh,0EBh,0A0h,0B0h,00Bh,0E8h,08Eh,000h ;0690
db 0A0h,0C7h,0B1h,0A2h,032h,0A7h,0A0h,0C8h,0B1h,0A2h,033h,0A7h,0A0h,0C9h,0B1h,0A2h ;06A0
db 034h,0A7h,0E8h,0F2h,0EAh,0BEh,000h,000h,080h,0BCh,088h,0A6h,000h,075h,00Ah,083h ;06B0
db 0C6h,008h,081h,0FEh,080h,000h,075h,0F0h,0C3h,0B9h,014h,000h,0B0h,000h,0FEh,0C8h ;06C0
db 075h,0FCh,0E2h,0FAh,0E8h,0C9h,0F3h,0E8h,016h,000h,0E8h,0D3h,0F9h,0E8h,04Dh,0E8h ;06D0
db 0EBh,0D3h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;06E0
db 053h,051h,083h,03Eh,064h,0C0h,000h,074h,032h,0FFh,00Eh,064h,0C0h,075h,02Ch,08Bh ;06F0
db 01Eh,060h,0C0h,08Bh,007h,0E6h,042h,08Ah,0C4h,0E6h,042h,08Bh,047h,002h,0A3h,064h ;0700
db 0C0h,083h,0C3h,004h,089h,01Eh,060h,0C0h,083h,03Eh,064h,0C0h,000h,075h,00Ch,0C7h ;0710
db 006h,062h,0C0h,000h,000h,0E4h,061h,024h,0FCh,0E6h,061h,059h,05Bh,0C3h,053h,051h ;0720
db 0B4h,000h,0D1h,0E0h,08Bh,0D8h,08Bh,09Fh,066h,0C0h,08Bh,007h,03Bh,006h,062h,0C0h ;0730
db 072h,020h,0E4h,061h,00Ch,003h,0E6h,061h,0B0h,0B6h,0E6h,043h,08Bh,047h,002h,0E6h ;0740
db 042h,08Ah,0C4h,0E6h,042h,08Bh,047h,004h,0A3h,064h,0C0h,083h,0C3h,006h,089h,01Eh ;0750
db 060h,0C0h,059h,05Bh,0C3h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;0760
db 0E8h,0ABh,0F1h,0BEh,080h,0C3h,0E8h,008h,0F2h,0BEh,097h,0C3h,0E8h,002h,0F2h,0BEh ;0770
db 0BEh,0C3h,0E8h,0FCh,0F1h,0BAh,001h,002h,0EEh,0ECh,024h,030h,03Ch,030h,074h,0F9h ;0780
db 0BAh,001h,002h,0FAh,0EEh,0ECh,024h,003h,03Ch,003h,075h,0F9h,0B4h,000h,0B9h,0FFh ;0790
db 000h,0ECh,00Ah,0C4h,0A8h,001h,075h,00Ch,088h,00Eh,016h,0A7h,080h,0CCh,001h,080h ;07A0
db 0FCh,003h,074h,012h,0A8h,002h,075h,00Ch,088h,00Eh,017h,0A7h,080h,0CCh,002h,080h ;07B0
db 0FCh,003h,074h,002h,0E2h,0DBh,0A0h,016h,0A7h,0A2h,0DBh,0C3h,0A2h,0DCh,0C3h,0B4h ;07C0
db 000h,0F6h,036h,0DDh,0C3h,000h,006h,0DCh,0C3h,028h,006h,0DBh,0C3h,0A0h,017h,0A7h ;07D0
db 0A2h,0D9h,0C3h,0A2h,0DAh,0C3h,0B4h,000h,0F6h,036h,0DDh,0C3h,000h,006h,0D9h,0C3h ;07E0
db 028h,006h,0DAh,0C3h,0E8h,027h,0F1h,0C3h,000h,000h,000h,000h,000h,000h,000h,000h ;07F0

.LIST

Data2End label     byte

Data2    ENDS

; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°
;
;                            Data segment
;
; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°

;þ
Data     SEGMENT   PARA

DataStrt label     byte                     ; start of data of segment

; ------ definition to display of factory in background of scene

                                          ;* initial videoline * 2
d0000    dw        45*2                     ; scene 4 until 7 (10 of lines)
         dw        45*2                     ; scene 8 until 11 (10 of lines)
         dw        39*2                     ; scene 12 and more (16 of lines)

                                          ;* address of picture of factory
d0006    dw        dc3e0                    ; scene 4 until 7
         dw        dc458                    ; scene 8 until 11
         dw        dc534                    ; scene 12 and more
                                            ; DC7bit4 end

                                          ;* initial position of picture
d000c    dw        34                       ; scene 4 until 7
         dw        30                       ; scene 8 until 11
         dw        20                       ; scene 12 and more

                                          ;* width of picture of factory (of byte)
d0012    dw        12                       ; scene 4 until 7
         dw        22                       ; scene 8 until 11
         dw        40                       ; scene 12 and more


d0018    db        0eh                      ; speed of decrease of fuel
d0019    db        10h,4,'LOW FUEL',0ffh    ; text

d0024    db        55h,0aah,0ffh,0ffh       ; tab. colors of lines according to of numbers of scene
d0028    db        0                        ; current color of lines
         db        7 dup(0)

                                          ;* definition of picture
                                            ; (each definition 8 of byte)
                                            ;   0: (1) height Y (number of lines)
                                            ;   1: (1) width X
                                            ;   2: (2) offset of picture - even
                                            ;   4: (2) offset of picture - odd
                                            ;   6: (2) 0
d0030    label     word

                                          ;* 0: plane
         dw        0f0fh,0,0e1h,0
         dw        0f0fh,1c2h,2a3h,0
         dw        0f0fh,384h,465h,0
         dw        0f05h,546h,591h,0
         dw        0,0,0,0
         dw        0,0,0,0
         dw        0,0,0,0
         dw        0,0,0,0
         dw        0,0,0,0

                                          ;* 1:
d0078    dw        728h,5dch,933h,0
         dw        620h,6f4h,0a4bh,0
         dw        51ah,7b4h,0b0bh,0
         dw        516h,836h,0b8dh,0
         dw        40fh,8a4h,0bfbh,0
         dw        30dh,8e0h,0c37h,0
         dw        309h,907h,0c5eh,0
         dw        305h,922h,0c79h,0
         dw        201h,931h,0c88h,0

                                          ;* 2:
d00c0    dw        0b10h,0c8ah,0e9ah,0
         dw        90dh,0d3ah,0f4ah,0
         dw        70ah,0dafh,0fbfh,0
         dw        607h,0df5h,1005h,0
         dw        405h,0e1fh,102fh,0
         dw        304h,0e33h,1043h,0
         dw        303h,0e3fh,104fh,0
         dw        202h,0e48h,1058h,0
         dw        101h,0e4ch,105ch,0

                                          ;* 3:
d0108    dw        92eh,25e6h,2a5bh,0
         dw        618h,2784h,2bf9h,0
         dw        515h,2814h,2c89h,0
         dw        511h,287dh,2cf2h,0
         dw        40dh,28d2h,2d47h,0
         dw        30ch,2906h,2d7bh,0
         dw        308h,292ah,2d9fh,0
         dw        205h,2942h,2db7h,0
         dw        204h,294ch,2dc1h,0

                                          ;* 4:
d0150    dw        60dh,2954h,2dc9h,0
         dw        50bh,29a2h,2e17h,0
         dw        509h,29d9h,2e4eh,0
         dw        407h,2a06h,2e7bh,0
         dw        407h,2a22h,2e97h,0
         dw        305h,2a3eh,2eb3h,0
         dw        203h,2a4dh,2ec2h,0
         dw        203h,2a53h,2ec8h,0
         dw        201h,2a59h,2eceh,0

                                          ;* 5: shot
d0198    dw        0,0,0,0                  ; 0 (is not used itself)
         dw        0,0,0,0                  ; 1 (is not used itself)
         dw        0,0,0,0                  ; 2 (is not used itself)
         dw        0,0,0,0                  ; 3 (is not used itself)
         dw        0,0,0,0                  ; 4 (is not used itself)
         dw        705h,0e4dh,105dh,0       ; 5 first position shots
         dw        703h,0e70h,1080h,0       ; 6
         dw        702h,0e85h,1095h,0       ; 7
         dw        701h,0e93h,10a3h,0       ; 8

                                          ;* 6:
d01e0    dw        1b29h,35fch,4608h,0
         dw        1b29h,35fch,4608h,0
         dw        151fh,3a4fh,4a5bh,0
         dw        0e15h,3cdah,4ce6h,0
         dw        80ch,3e00h,4e0ch,0
         dw        708h,3e60h,4e6ch,0
         dw        606h,3e98h,4ea4h,0
         dw        504h,3ebch,4ec8h,0
         dw        403h,3ed0h,4edch,0

                                          ;* 7:
d0228    dw        1b30h,10aah,1b48h,0
         dw        1520h,15bah,2058h,0
         dw        0f18h,185ah,22f8h,0
         dw        910h,19c2h,2460h,0
         dw        70eh,1a52h,24f0h,0
         dw        60ch,1ab4h,2552h,0
         dw        508h,1afch,259ah,0
         dw        406h,1b24h,25c2h,0
         dw        304h,1b3ch,25dah,0

                                          ;* 8:
d0270    dw        60dh,2954h,2dc9h,0
         dw        50bh,29a2h,2e17h,0
         dw        509h,29d9h,2e4eh,0
         dw        407h,2a06h,2e7bh,0
         dw        407h,2a22h,2e97h,0
         dw        305h,2a3eh,2eb3h,0
         dw        203h,2a4dh,2ec2h,0
         dw        203h,2a53h,2ec8h,0
         dw        201h,2a59h,2eceh,0

                                          ;* 9:
d02b8    dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0
         dw        203h,4ee8h,4eeeh,0

.XLIST
INCLUDE  ZXDAT1.ASM                         ; pictures of object
INCLUDE  ZXDAT2.ASM                         ; masks of picture of object
.LIST

da0e8    label     byte                     ; picture gets worse in background
                                            ;  10 of lines of 80 in bytes

.XLIST
db 055h,055h,0D5h,055h,055h,055h,055h,055h                                         ;A0E8
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;A0F0
db 055h,055h,055h,055h,055h,055h,05Dh,055h,055h,07Fh,055h,055h,055h,055h,055h,055h ;A100
db 055h,05Dh,055h,07Fh,055h,055h,055h,055h,055h,055h,055h,055h,057h,055h,055h,0F5h ;A110
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,05Fh,055h,055h ;A120
db 055h,055h,055h,055h,055h,055h,07Dh,055h,055h,057h,0F5h,07Fh,055h,055h,057h,055h ;A130
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;A140
db 055h,055h,055h,055h,055h,055h,07Eh,0D5h,057h,0EBh,0D5h,055h,055h,055h,055h,055h ;A150
db 055h,0EFh,057h,0BBh,0D5h,055h,055h,055h,055h,055h,055h,055h,07Bh,0E6h,0D7h,0FDh ;A160
db 055h,055h,055h,055h,055h,055h,055h,057h,0D5h,055h,055h,055h,055h,07Fh,0D5h,055h ;A170
db 055h,055h,055h,055h,07Dh,055h,0FFh,055h,055h,05Fh,0FDh,0BAh,095h,055h,05Fh,0D5h ;A180
db 055h,055h,055h,05Dh,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,057h ;A190
db 055h,055h,055h,055h,055h,055h,0FAh,0F5h,06Fh,0BAh,0E5h,055h,055h,055h,055h,055h ;A1A0
db 056h,0FEh,0DEh,0BFh,0BDh,055h,055h,055h,055h,055h,055h,055h,0BBh,0EFh,0AFh,0FBh ;A1B0
db 095h,055h,055h,055h,055h,055h,055h,06Ah,0F5h,055h,055h,055h,055h,0FFh,0FDh,055h ;A1C0
db 055h,055h,055h,057h,0BBh,057h,0BFh,095h,055h,07Ah,0EFh,0ABh,0B5h,055h,0EFh,0E5h ;A1D0
db 055h,055h,055h,0FBh,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,05Fh ;A1E0
db 0D5h,055h,055h,055h,055h,057h,0AFh,0ADh,0AAh,0AAh,0BDh,055h,055h,055h,055h,055h ;A1F0
db 05Fh,0ABh,0AAh,0AFh,0EAh,095h,055h,055h,055h,055h,055h,06Bh,0EFh,0BAh,0AEh,0AEh ;A200
db 0F9h,055h,055h,055h,055h,055h,055h,0BEh,0EEh,055h,055h,057h,057h,0BEh,0FBh,0D5h ;A210
db 055h,055h,055h,07Fh,0AFh,09Eh,0EBh,0F5h,055h,0AAh,0ABh,0AAh,0A9h,05Ah,0ABh,0A9h ;A220
db 055h,055h,05Eh,0AEh,095h,055h,055h,055h,055h,05Ah,095h,055h,055h,055h,069h,07Bh ;A230
db 0FDh,055h,055h,056h,0AEh,0BEh,0ABh,0AAh,0AAh,0AAh,0AAh,095h,055h,055h,055h,055h ;A240
db 06Ah,0AAh,0EAh,0AAh,0BBh,0A9h,055h,055h,055h,055h,055h,0AAh,0AAh,0AAh,0ABh,0BBh ;A250
db 0EEh,095h,055h,055h,057h,095h,056h,0ABh,0BBh,0D5h,055h,05Fh,09Ah,0AEh,0AAh,0E9h ;A260
db 055h,055h,056h,0BAh,0FAh,0ABh,0AAh,0FDh,056h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A270
db 055h,055h,06Ah,0AAh,0A5h,055h,055h,055h,055h,06Ah,0A5h,055h,055h,06Ah,0AAh,0AAh ;A280
db 0EBh,095h,055h,05Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A9h,055h,055h,055h,05Ah ;A290
db 0AAh,0AAh,0AAh,0AAh,0AEh,0AAh,055h,055h,055h,055h,06Ah,0AAh,0AAh,0AAh,0AAh,0EAh ;A2A0
db 0BEh,0A9h,055h,055h,05Ah,0A5h,05Ah,0AAh,0AAh,0A5h,055h,0AAh,0AAh,0AAh,0AAh,0AAh ;A2B0
db 055h,055h,06Ah,0AFh,0AAh,0AAh,0AAh,0AAh,05Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A2C0
db 0A5h,055h,0AAh,0AAh,0AAh,055h,055h,055h,055h,0AAh,0A9h,055h,055h,0AAh,0AAh,0AAh ;A2D0
db 0AAh,0A9h,055h,06Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,095h,055h,055h,0AAh ;A2E0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A5h,055h,055h,05Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A2F0
db 0AAh,0AAh,095h,055h,06Ah,0A9h,06Ah,0AAh,0AAh,0A9h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A300
db 0A5h,056h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,06Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A310
db 0AAh,056h,0AAh,0AAh,0AAh,095h,05Ah,055h,056h,0AAh,0AAh,0A5h,05Ah,0AAh,0AAh,0AAh ;A320
db 0AAh,0AAh,055h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A9h,055h,05Ah,0AAh ;A330
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,095h,056h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A340
db 0AAh,0AAh,0A5h,055h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A350
db 0AAh,05Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A360
db 0AAh,0AAh,0AAh,0AAh,0AAh,0A5h,0AAh,0A5h,05Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A370
db 0AAh,0AAh,096h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,095h,06Ah,0AAh ;A380
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A9h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A390
db 0AAh,0AAh,0AAh,096h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A3A0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A3B0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A3C0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A3D0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A3E0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;A3F0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh                                         ;A400
.LIST

da408    label     byte                     ; table of numbers of lines ground
                                            ;  (13 of phase of 8 in lines)
         db        4,11,20,31,47,72,106,255
         db        4,11,20,32,48,74,109,255
         db        5,12,21,33,50,76,112,255
         db        5,12,21,34,52,78,115,255
         db        1,6,13,22,35,54,80,118
         db        1,6,13,23,36,56,82,121
         db        1,7,14,24,37,58,85,124
         db        2,7,14,25,38,60,88,127
         db        2,8,15,26,39,62,91,130
         db        2,8,16,27,40,64,94,133
         db        3,9,17,28,41,66,97,136
         db        3,9,18,29,43,68,100,139
         db        3,10,19,30,45,70,103,143

da470    label     byte                     ; picture gates/of disk to passing
                                            ;   8 of lines of 3 in bytes

db 055h,0FFh,055h,057h,03Ch,0D5h,05Eh,0C0h,035h,07Bh,0EEh,03Dh,0EFh,0BFh,08Fh,05Ah ;A470
db 80h,25h,56h,0,0d5h,55h,0bfh,55h

da488    label     byte                     ; picture of life (plane)
                                            ;   6 of lines of 6 in bytes
db 55h,55h,0,0,55h,55h,55h,45h
db 54h,15h,51h,55h,55h,51h,40h,1,45h,55h,55h,0,0FCh,3Fh,0,55h
db 40h,3,0ABh,0EAh,0C0h,1,55h,50h,0FCh,3Fh,5,55h

         db        0,0,0,0

da4b0    dw        200 dup(0)               ; table of addresses of videolines

da640    dw        16 dup(0)                ; table of addresses of action of object
da660    dw        16 dup(0)                ; table of storage of addresses of action of object

da680    dw        0                        ; pointer of generator random
         dw        0
da684    dw        0
da686    dw        0
;þ
da688    db        MAXOBJ*8 dup(0)          ; table of definitions of object
                                            ;  0: (1) type of object (0=nothing)
                                            ;          0 = nothing
                                            ;          1 = rocket
                                            ;          2 = disk
                                            ;          3 =
                                            ;          4 = big UFO
                                            ;          5 = shot
                                            ;          6 = space ship
                                            ;          7 =
                                            ;          8 =
                                            ;          9 =
                                            ;  1: (1) position of object X
                                            ;  2: (1) coordinates of object Y
                                            ;  3: (1) size of object (phase)
                                            ;  4: (1)
                                            ;  5: (1) increment coordinates X
                                            ;  6: (1) increment coordinates Y
                                            ;  7: (1) bit 3: 1=direction of movement left
                                            ;         bit 7: 1=object handled


         db        0
da709    db        2,3,3,4,4,4,5,5,5,0,0    ; table of size of object
da714    db        80                       ; number of byte to videoline
da715    db        MAXFAZE                  ; max. number of phase to object

da716    db        0                        ; length of pointer of fuel,
                                            ; number of life to display,
                                            ; initial line of picture of factory*2

da717    db        0                        ; initial line of picture HIGH,
                                            ; number of remaining of positions of life to erase


da718    db        0                        ; address of picture of factory, pointer
                                            ; numbers lines to display of picture
da719    db        0

da71a    db        0                        ; initial position of picture of factory,
                                            ; initial offset of picture to shows.
da71b    db        0                        ; correction items to word

da71c    dw        0                        ; width of picture of factory (of byte/of line)

; ------ handling display of object

da71e    db        0                        ; line of found of object to handling
da71f    db        0                        ; 0FFh=flag finding of object to handling
da720    db        0                        ; storage of offset of object


da721    db        0                        ; height of picture (number of lines),
                                            ;  height of tested of object Y
da722    db        0                        ; width of picture (number of byte)
                                            ;  width of tested of object X
         db        0
         db        0
         db        0
da726    db        0                        ; width of whole of picture (of byte),
                                            ;  dimension tested shots Y
da727    db        0                        ; dimension tested shots X
da728    db        0                        ; position of picture X, position shots
da729    db        0                        ; coordinates of picture Y, position.Y shots
da72a    dw        0                        ; address masks of picture to display
da72c    dw        0                        ; address of picture to display

         db        0
da72f    db        0                        ; limited width of picture (of byte)
         db        0                        ; (filler for of conversion to word)
;þ
da731    db        0                        ; counter of lines of picture to display
da732    db        0                        ; number of picture to display
                                            ;   3=shadow of plane
da733    db        0                        ; position to display of picture X,
                                            ;   generated direction of movement of disk
da734    db        0                        ; line to display of picture Y,
                                            ;   position generated of disk X
da735    db        0                        ; storage of offset definition UFO,
                                            ;   storage of offset definition shots,
                                            ;   number generated of disk
da736    db        0                        ; command from keyboard
                                            ;   bit 2: up, increase of speed
                                            ;   bit 3: down, of decrease of speed
                                            ;   bit 4: left
                                            ;   bit 5: firing
                                            ;   bit 7: right
da737    db        0
da738    db        0                        ; counter of increment of fraction score
da739    db        0                        ; flag, that itself has to pass with gates
da73a    db        0
da73b    db        0                        ; number of explosion to generation
da73c    db        0
da73d    db        0
da73e    db        0                        ; number of scene and subscene in BCD of shape
da73f    db        0                        ; 0FFh=displays itself intro of scene; 0=not
da740    db        0                        ; direction of movement of plane
                                            ;     (0=left, 1=directly, 2=right)
da741    db        0                        ; counter of delay between with shots
da742    db        0                        ; counter for generation next gates
da743    db        0                        ; counter for generation next of disk
da744    db        0                        ; counter of delay for generation UFO
da745    db        0
da746    db        0                        ; score at in last adding of life
da747    db        0                        ; counter for generation bombs UFO
da748    db        0                        ; counter for generation bombs gates
da749    db        0                        ; counter for generation bombs of ship
da74a    db        0                        ; counter of handling stars

         db        90h                      ; = EVEN
;         EVEN ; (90h)

da74c    db        0                        ; stock of fuel - byte 0
da74d    db        0                        ; stock of fuel - byte 1
da74e    db        0                        ; stock of fuel - byte 2

         db        0
         db        0
         db        0
         db        0
da753    db        0                        ; phase in table of lines
da754    db        0                        ; relative flown away distance
da755    db        0                        ; shift of base at of shift of rocket
da756    db        0
da757    db        0
da758    db        0                        ; speed of flight (30 until 120)
da759    db        0                        ; position of plane horizontally X
da75a    db        0                        ; position of plane vertically Y
da75b    db        0                        ; control: 1=joystick, 0=keyboard

; ------ definition current of scene

da75c    db        0                        ; acceleration of shift of base X
da75d    db        0                        ; speed generation of gates
da75e    db        0                        ; speed generation of disk
da75f    db        0
da760    db        0                        ; speed generation of big UFO
da761    db        0
da762    db        0
da763    db        0                        ; number of remaining of gates/of disk to pass.
         db        0
da765    db        0                        ; width gates (number of positions X)
da766    db        0                        ; speed generation bombs UFO
da767    db        0                        ; speed generation bombs gates
da768    db        0                        ; speed generation bombs of ship
da769    db        0                        ; parameters
                                            ;   bit 1: 1=not displayed ground
                                            ;   bit 2: 1=only 1 group of disk
                                            ;   bit 3: 1=possible generation of disk
                                            ;   bit 4: 1=possible generation UFO

da76a    db        0                        ; number of life (INIT. 3)
da76b    db        0                        ; number of scene (0 until 19)
da76c    db        0                        ; speed firing (INIT. 8)
da76d    db        0                        ; center shots in of direction Y

                                          ;* maximal score (8 digits BCD)
da76e    db        0                        ; highest 2 digits score (=0)
da76f    db        0
da770    db        0
da771    db        0                        ; lowest 2 digits score

                                          ;* achieved score (8 digits BCD)
da772    db        0                        ; highest 2 digits score (=0)
da773    db        0
da774    db        0
da775    db        0                        ; lowest 2 digits score

da776    db        1ch,17h,11h,0eh,7,4,2,1,0,0
da780    dw        20h dup(0)               ; storage of addresses stars in of video memory

da7c0    dw        0                        ; counter of step of intro of tone
da7c2    dw        0                        ; separating constant of intro of tone

                                          ;* table of keys password ("^Round")
da7c4    dw        250bh                    ; ^To
         dw        1655h                    ; At
         dw        264ch                    ; L
         dw        1e41h                    ; A
         dw        1f53h                    ; With

da7ce    dw        0                        ; pointer in table password

da7d0    db        0
         db        0
         db        30h,36h,34h,39h

da7d6    db        20h dup(8 dup(0))        ; table of definitions stars
                                            ;   0: coordinates X (0 until 79)
                                            ;   1:
                                            ;   2: coordinates Y (0 until 99)
                                            ;   3: increment of fraction X
                                            ;   4: increment of fraction Y
                                            ;   5: fraction coordinates X
                                            ;   6: fraction coordinates Y
                                            ;   7:

; da8d6 ; (it is approximately nonsense)
         db        0c0h
         db        30h
         db        0ch
         db        3

da8da    db        0                        ; 1=flag changes position stars
da8db    db        0                        ; 1=flag calibration of joystick
da8dc    db        0                        ; counter of passes of test of joystick
da8dd    db        0                        ; 1=flag, that not joystick

da8de    label     byte                     ; table of definitions of scenes
         db        5,20h,0,0,0,0,0,0ah,38h,22h,0,0,0,0                ; 0 (1.0)
         db        5,20h,60h,30h,0,0,0,0fh,38h,22h,0,0,0,8            ; 1 (1.1)
         db        5,20h,60h,30h,38h,20h,0,14h,38h,22h,0,0,0,18h      ; 2 (1.2)
         db        5,0,20h,38h,0,0,60h,0ah,38h,0,0,0,8,0eh            ; 3 (1.3)
         db        5,2ch,0,0,0,0,0,0fh,3ch,1eh,0,20h,0,20h            ; 4 (2.0)
         db        5,2eh,58h,38h,0,0,0,14h,3ch,1eh,0,28h,0,28h        ; 5 (2.1)
         db        5,2eh,50h,38h,30h,28h,0,19h,3ch,1eh,38h,28h,0,0b8h ; 6 (2.2)
         db        5,0,20h,48h,0,0,60h,0ah,3ch,0,0,0,6,0eh            ; 7 (2.3)
         db        5,28h,0,0,0,0,0,14h,48h,16h,0,18h,0,20h            ; 8 (3.0)
         db        5,2ah,50h,3ch,30h,30h,0,19h,48h,1ah,0,20h,0,38h    ; 9 (3.1)
         db        5,2ah,48h,3ch,28h,30h,0,1eh,48h,1ah,28h,20h,0,0b8h ; 10 (3.2)
         db        5,0,20h,4ch,0,0,60h,0ah,48h,0,0,0,4,0eh            ; 11 (3.3)
         db        5,24h,80h,30h,0,0,0,19h,50h,0eh,20h,10h,0,28h      ; 12 (4.0)
         db        5,26h,40h,30h,20h,40h,0,1eh,50h,16h,18h,18h,0,0b8h ; 13 (4.1)
         db        5,26h,30h,30h,20h,40h,0,23h,50h,16h,10h,18h,0,0b8h ; 14 (4.2)
         db        5,0,20h,40h,0,0,60h,0ah,40h,0,0,0,4,0eh            ; 15 (4.3)
         db        5,20h,60h,50h,0,0,0,1eh,50h,0ah,0,10h,0,28h        ; 16 (5.0)
         db        5,22h,20h,50h,20h,40h,0,23h,54h,12h,10h,10h,0,0b8h ; 17 (5.1)
         db        5,22h,20h,50h,10h,50h,0,1eh,54h,12h,8,10h,0,0b8h   ; 18 (5.2)
         db        5,0,20h,60h,0,0,70h,0ah,40h,0,0,0,4,0eh            ; 19 (5.3)

da9f6    db        0dh,16h,'COPYRIGHT 1984',0ffh       ; text
daa07    db        9,17h,'SEGA ENTERPRISES, INC.',0ffh ; text - license info.
daa20    db        0ch,8,'ENTERING SECTOR',0ffh        ; text
daa32    db        3,0,'SCORE:',0ffh                   ; text
daa3b    db        1ah,0,'HIGH:',0ffh                  ; text
daa43    db        0dh,0bh,'USING JOYSTICK',0ffh       ; text
daa54    db        0dh,0bh,'USING KEYBOARD',0ffh       ; text
         db        11 dup(0)
daa70    label     byte                                ; pictures digits
.XLIST
db 054h,000h,001h,055h,043h,0FFh,0FCh,015h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AA70
db 03Fh,0C0h,03Fh,0C5h,03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h ;AA80
db 03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h ;AA90
db 03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h,03Fh,015h,04Fh,0C5h,03Fh,0C0h,03Fh,0C5h ;AAA0
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,043h,0FFh,0FCh,015h,054h,000h,001h,055h ;AAB0
db 055h,050h,001h,055h,055h,04Fh,0F1h,055h,055h,03Fh,0F1h,055h,054h,0FFh,0F1h,055h ;AAC0
db 050h,00Fh,0F1h,055h,055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h ;AAD0
db 055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h ;AAE0
db 055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h,055h,04Fh,0F1h,055h,050h,03Fh,0FCh,005h ;AAF0
db 053h,0FFh,0FFh,0C5h,053h,0FFh,0FFh,0C5h,053h,0FFh,0FFh,0C5h,050h,000h,000h,005h ;AB00
db 050h,000h,000h,055h,04Fh,0FFh,0FFh,015h,03Fh,0F3h,0FFh,0C5h,03Fh,0C4h,0FFh,0C5h ;AB10
db 000h,004h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h ;AB20
db 055h,053h,0FFh,015h,055h,04Fh,0FCh,055h,055h,03Fh,0F1h,055h,054h,0FFh,0C5h,055h ;AB30
db 053h,0FFh,015h,055h,04Fh,0FCh,055h,055h,03Fh,0F1h,055h,055h,03Fh,0F0h,000h,005h ;AB40
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,000h,000h,000h,005h ;AB50
db 000h,000h,000h,055h,03Fh,0FFh,0FFh,005h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AB60
db 000h,003h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h ;AB70
db 050h,003h,0FFh,0C5h,053h,0FFh,0FFh,015h,050h,003h,0FFh,0C5h,055h,054h,0FFh,0C5h ;AB80
db 055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,000h,003h,0FFh,0C5h ;AB90
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,005h,000h,000h,000h,055h ;ABA0
db 055h,055h,000h,005h,055h,054h,0FFh,0C5h,055h,053h,0FFh,0C5h,055h,04Fh,0FFh,0C5h ;ABB0
db 055h,03Fh,0FFh,0C5h,054h,0FFh,0FFh,0C5h,053h,0F0h,0FFh,0C5h,04Fh,0C4h,0FFh,0C5h ;ABC0
db 03Fh,0C0h,0FFh,0C1h,03Fh,0FFh,0FFh,0F1h,03Fh,0FFh,0FFh,0F1h,03Fh,0FFh,0FFh,0F1h ;ABD0
db 03Fh,0FFh,0FFh,0F1h,000h,000h,000h,001h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h ;ABE0
db 055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,054h,000h,005h ;ABF0
db 000h,000h,000h,005h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AC00
db 03Fh,0F0h,000h,005h,03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h,03Fh,0FCh,005h,055h ;AC10
db 03Fh,0FFh,0F0h,055h,03Fh,0FFh,0FFh,005h,040h,000h,0FFh,0C5h,055h,055h,03Fh,0C5h ;AC20
db 055h,055h,04Fh,0C5h,055h,055h,04Fh,0C5h,055h,055h,03Fh,0C5h,000h,000h,03Fh,0C5h ;AC30
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,015h,03Fh,0FFh,0F0h,055h,000h,000h,005h,055h ;AC40
db 050h,000h,000h,015h,04Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AC50
db 03Fh,0FCh,0FFh,0C5h,03Fh,0F1h,000h,005h,03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h ;AC60
db 03Fh,0F0h,000h,055h,03Fh,0FFh,0FFh,015h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AC70
db 03Fh,0FFh,0FFh,0C5h,03Fh,0C3h,0FFh,0C5h,03Fh,014h,0FFh,0C5h,03Fh,0C3h,0FFh,0C5h ;AC80
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,04Fh,0FFh,0FFh,015h,050h,000h,000h,055h ;AC90
db 000h,000h,000h,005h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;ACA0
db 000h,000h,0FFh,0C5h,055h,054h,0FFh,0C5h,055h,053h,0FFh,015h,055h,04Fh,0FCh,055h ;ACB0
db 055h,03Fh,0F1h,055h,054h,0FFh,0C5h,055h,053h,0FFh,015h,055h,04Fh,0FCh,055h,055h ;ACC0
db 03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h ;ACD0
db 03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h,03Fh,0F1h,055h,055h,000h,001h,055h,055h ;ACE0
db 050h,000h,000h,055h,04Fh,0FFh,0FFh,015h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;ACF0
db 03Fh,0F0h,0FFh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h ;AD00
db 04Fh,0F0h,0FFh,015h,053h,0FFh,0FCh,055h,053h,0FFh,0FCh,055h,04Fh,0F0h,0FFh,015h ;AD10
db 03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0C5h,03Fh,0F0h,0FFh,0C5h ;AD20
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,04Fh,0FFh,0FFh,015h,050h,000h,000h,055h ;AD30
db 050h,000h,000h,055h,04Fh,0FFh,0FFh,015h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AD40
db 03Fh,0C3h,0FFh,0C5h,03Fh,014h,0FFh,0C5h,03Fh,0C3h,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h ;AD50
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,04Fh,0FFh,0FFh,0C5h,050h,000h,0FFh,0C5h ;AD60
db 055h,054h,0FFh,0C5h,055h,054h,0FFh,0C5h,000h,004h,0FFh,0C5h,03Fh,0F3h,0FFh,0C5h ;AD70
db 03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,03Fh,0FFh,0FFh,0C5h,040h,000h,000h,015h ;AD80
.LIST

dad90    db        0                        ; correction of random of numbers

         db        90h                      ; = EVEN
;         EVEN

dad92    label     word                     ; table of addresses of movement of object
.XLIST
         dw        dade0-1                  ; 0 shot (UFO)
         dw        dadf3-1                  ; 1 left column gates
         dw        dae2b-1                  ; 2 right column gates (UFO)
         dw        dae65-1                  ; 3 space ship 0 (is ground), disk 0
         dw        dae6d-1                  ; 4 space ship 1 (is ground), disk 1
         dw        dae75-1                  ; 5 space ship 2 (is ground), disk 2
         dw        dae7d-1                  ; 6 space ship 3 (is ground), disk 3

         dw        dae83-1                  ; 7 explosion of disk, UFO
         dw        dae9d-1                  ; 8 explosion of disk, UFO
         dw        dae8b-1                  ; 9 explosion of rocket
         dw        dae9e-1                  ; 10 big UFO
         dw        daec0-1                  ; 11
         dw        daee2-1                  ; 12 bomb space of ship, UFO
         dw        daeef-1                  ; 13 bomb gates (left)
         dw        daef4-1                  ; 14 bomb gates (right)

         dw        daef9-1                  ; 15 space ship 0 (not ground)
         dw        daf30-1                  ; 16 space ship 1 (not ground)
         dw        daf69-1                  ; 17 ... next movement
         dw        daf80-1                  ; 18 ... next movement

         dw        daf97-1                  ; 19 star right 0
         dw        daf9c-1                  ; 20 star right 1
         dw        dafa3-1                  ; 21 star right 2
         dw        dafaa-1                  ; 22 star right 3
         dw        dafaf-1                  ; 23 star right 4
         dw        dafb6-1                  ; 24 star right 5

         dw        dafbd-1                  ; 25 star left 0
         dw        dafc2-1                  ; 26 star left 1
         dw        dafc9-1                  ; 27 star left 2
         dw        dafd0-1                  ; 28 star left 3
         dw        dafd5-1                  ; 29 star left 4
         dw        dafdc-1                  ; 30 star left 5

         dw        dafe3-1                  ; 31 ?
         dw        daff2-1                  ; 32 ?
         dw        db001-1                  ; 33 ?
         dw        db010-1                  ; 34 ?
         dw        db01f-1                  ; 35 ?
         dw        db024-1                  ; 36 ?
         dw        db033-1                  ; 37 ?
         dw        db042-1                  ; 38 ?

; ------ action of object

; bit 7 = 0: bit 0 until bit 6 = increment coordinates Y
;     follows status byte:
;                            bit 0: 1=increase of increment X; 0=of decrease of increment X
;                            bit 1: 1=decrease of object; 0=enlargement of object
;                            bit 2: 1=direction of shift Y down, 0=direction up
;                            bit 3: 1=direction of shift X right, 0=direction left
;                            bit 4: 1=change of increment coordinates X
;                            bit 5: 1=change of size of object
;                            bit 6: 1=has to be shift in of direction Y (direction bit 2)
;                            bit 7: 1=has to be shift in of direction X (direction bit 3)
; bit 7 = 1: bit 0 until bit 6 = command
;                  0 = of setting new of offset of pointer of action (follows word of offset)
;                  1 = of setting of type of object (follows byte of type of object)
;                  2 = end of movement - cancel of object
;                  3 = of calls of subroutine (storage current of pointer, follows word)
;                  4 = return from of subroutine (return current of pointer)
;                  5 = of setting of increment coordinates X (follows byte of increment X)
;                  6 = test passing of rocket by gate
;                  7 = generation new of movement of object 17 or 18
;þ
dade0    label     byte                     ; 0: shot

         db        24                       ; speed Y
         db        bit6                     ; shift in of direction Y up
         db        bit7 + 3                 ; calls of subroutine
         dw        dadec                    ; .... address
         db        bit7 + 3                 ; calls of subroutine
         dw        dadec                    ; .... address
         db        bit7 + 3                 ; calls of subroutine
         dw        dadec                    ; .... address
         db        bit7 + 2                 ; end of movement - cancel of object

dadec    label     byte
         db        bit4                     ;
         db        72h
         db        4,40h                    ; increment Y, shift Y up
         db        4,40h                    ; increment Y, shift Y up
         db        bit7 + 4                 ; return from of subroutine


dadf3    label     byte                     ; 1: left column gates
         db        2                        ; speed Y
         db        bit2+bit5+bit6           ; decrease, shift down
         db        1                        ; speed Y
         db        bit2+bit5+bit6           ; decrease, shift down
         db        1
         db        bit2+bit6+bit7           ; shift down left
         db        3
         db        bit2+bit6                ; shift down
         db        1
         db        bit2+bit6+bit7           ; shift down left
         db        bit7 + 3                 ; calls of subroutine
         dw        db179                    ; ... (address)
         db        bit7 + 3                 ; calls of subroutine
         dw        db179                    ; ... (address)
         db        bit7 + 3                 ; calls of subroutine
         dw        db179                    ; ... (address)
         db        2
         db        bit2+bit6                ; shift down
         db        1
         db        bit2+bit5+bit6           ; decrease, shift down
         db        1
         db        bit2+bit6+bit7           ; shift down left
         db        bit7 + 3                 ; calls of subroutine
         dw        db180                    ; ... (address)
         db        2
         db        bit2+bit6                ; shift down
         db        1
         db        bit2+bit6                ; shift down
         db        1
         db        bit2+bit6+bit7           ; shift down left
         db        bit7 + 3                 ; calls of subroutine
         dw        db179                    ; ... (address)
         db        bit7 + 3                 ; calls of subroutine
         dw        db184                    ; ... (address)
         db        bit7 + 3                 ; calls of subroutine
         dw        db179                    ; ... (address)
         db        bit7 + 3                 ; calls of subroutine
         dw        db180                    ; ... (address)
         db        bit7 + 6                 ; test passing of rocket by gate
         db        bit7 + 3                 ; calls of subroutine
         dw        db179                    ; ... (address)
         db        bit7 + 3                 ; calls of subroutine
         dw        db180                    ; ... (address)
         db        40
         db        bit2+bit6+bit7           ; shift down left
         db        bit7 + 2                 ; end of movement - cancel of column


dae2b    label     byte                     ; 2: right column gates

db 002h,064h,001h,064h,001h ;AE20
db 0CCh,003h,044h,001h,0CCh,083h,089h,0B1h,083h,089h,0B1h,083h,089h,0B1h,002h,044h ;AE30
db 001h,064h,001h,0CCh,083h,090h,0B1h,002h,044h,001h,044h,001h,0CCh,083h,089h,0B1h ;AE40
db 083h,094h,0B1h,083h,089h,0B1h,083h,090h,0B1h,086h,083h,089h,0B1h,083h,090h,0B1h ;AE50
db 028h,0CCh,082h,070h,040h


dae65    label     byte                     ; 3: space ship 0 (is ground), disk 0
db 083h,029h,0B1h,083h,040h,0B1h,070h,040h

dae6d    label     byte                     ; 4: space ship 1 (is ground), disk 1
db 083h,029h,0B1h ;AE60
db 083h,068h,0B1h,070h,040h

dae75    label     byte                     ; 5: space ship 2 (is ground), disk 2
db 083h,051h,0B1h,083h,068h,0B1h,070h,040h

dae7d    label     byte                     ; 6: space ship 3 (is ground), disk 3
db 083h,051h,0B1h ;AE70
db 083h,040h,0B1h

dae83    label     byte                     ; 7: explosion of disk, UFO
db 081h,007h,085h,010h,005h,000h,005h,020h

dae8b    label     byte                     ; 9 explosion of rocket
db 085h,010h,005h,0A8h,005h ;AE80
db 022h,005h,022h,005h,0AAh,005h,022h,005h,022h,005h,022h,005h,022h

dae9d    label     byte                     ; 8: explosion of disk, UFO
db 082h

dae9e    label     byte                     ; 10: big UFO
db 004h,0C4h ;AE90
db 004h,0E4h,001h,020h,083h,01Ah,0B1h,010h,0C4h,001h,020h,083h,08Fh,0B0h,010h,0CCh ;AEA0
db 008h,0ECh,001h,020h,083h,0DCh,0B0h,020h,0C4h,001h,020h,083h,051h,0B0h,07Fh,0CCh ;AEB0

daec0    label     byte                     ; 11:
db 004h,0CCh,004h,0ECh,001h,020h,083h,0AEh,0B0h,010h,0CCh,001h,020h,083h,0FBh,0B0h ;AEC0
db 010h,0C4h,008h,0E4h,001h,020h,083h,070h,0B0h,020h,0CCh,001h,020h,083h,0BDh,0B0h ;AED0
db 07Fh,0C4h

daee2    label     byte                     ; 12: bomb space of ship, UFO
db 083h,0E8h,0AEh,080h,0E2h,0AEh,004h,0C4h,004h,064h,008h,064h,084h

daeef    label     byte                     ; 13: bomb gates (left)
         db 07Fh ;AEE0
         db 080h
         db        bit7 + 0
         dw        daeef


daef4    label     byte
         db 07Fh,088h                           ; 14: bomb gates (right)
         db        bit7 + 0
         dw        daef4

daef9    label     byte                     ; 15: space ship 0 (not ground)
db 008h,040h,010h,0BAh,008h,040h,008h ;AEF0
db 0C0h,048h,080h,008h,040h,010h,0B2h,008h,040h,008h,0C8h,048h,0BAh,008h,0C8h,004h ;AF00
db 050h,004h,0C0h,010h,0A2h,002h,0C0h,002h,0FAh,008h,080h,002h,0C8h,002h,072h,002h ;AF10
db 080h,002h,0C0h,002h,0EAh,002h,080h,002h,0E2h,008h,088h,008h,080h,008h,088h,087h ;AF20

daf30    label     byte                     ; 16: space ship 1 (not ground)
db 008h,040h,010h,0C0h,010h,0B2h,008h,040h,008h,0C8h,048h,088h,008h,040h,010h,0BAh ;AF30
db 008h,040h,008h,0C0h,048h,0B2h,008h,0C0h,004h,050h,004h,0C8h,010h,0AAh,002h,0C8h ;AF40
db 002h,0F2h,008h,088h,002h,0C0h,002h,072h,002h,088h,002h,0C8h,002h,0E2h,002h,088h ;AF50
db 002h,0EAh,008h,080h,008h,088h,008h,080h,087h

daf69    label     byte                     ; 17: ... next movement
db 002h,0ECh,010h,0A0h,004h,0FDh,010h ;AF60
db 088h,004h,0E4h,020h,080h,008h,0FDh,020h,0A8h,008h,0E4h,040h,0A0h,07Fh,0DDh,082h ;AF70

daf80    label     byte                     ; 18: ... next movement
db 002h,0E4h,010h,0A8h,004h,0F5h,010h,080h,004h,0ECh,020h,088h,008h,0F5h,020h,0A0h ;AF80
db 008h,0ECh,040h,0A8h,07Fh,0D5h,082h

daf97    label     byte                     ; 19: star right 0
db 07Fh,040h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        daf97                    ; new address of movement

daf9c    label     byte                     ; 20: star right 1
db 001h,040h,001h,0C8h ;AF90
         db        bit7 + 0                 ; command for of repeat of movement
         dw        daf9c                    ; new address of movement



dafa3    label     byte                     ; 21: star right 2
db 001h,088h,001h,0C8h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafa3

dafaa    label     byte                     ; 22: star right 3
db 07Fh,088h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafaa

dafaf    label     byte                     ; 23: star right 4
db 001h ;AFA0
db 088h,001h,0CCh
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafaf


dafb6    label     byte                     ; 24: star right 5
db 001h,044h,001h,0CCh
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafb6


dafbd    label     byte                     ; 25: star left 0
db 07Fh,044h    ;AFB0
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafbd


dafc2    label     byte                     ; 26: star left 1
db 001h,044h,001h,0C4h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafc2


dafc9    label     byte                     ; 27: star left 2
db 001h,080h,001h,0C4h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafc9


dafd0    label     byte                     ; 28: star left 3
db 07Fh,080h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafd0


dafd5    label     byte                     ; 29: star left 4
db 001h,080h,001h,0C0h
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafd5


dafdc    label     byte                     ; 30: star left 5
db 001h,040h,001h,0C0h ;AFD0
         db        bit7 + 0                 ; command for of repeat of movement
         dw        dafdc


dafe3    label     byte                     ; 31 ?
db 081h,004h,083h,0EBh,0AFh,080h,0E3h,0AFh,004h,0C0h,004h,060h,008h ;AFE0
db 060h,084h

daff2    label     byte                     ; 32 ?
db 081h,004h,083h,0FAh,0AFh,080h,0F2h,0AFh,004h,0C0h,004h,0E8h,008h,0E8h ;AFF0
db 084h

db001    label     byte                     ; 33 ?
db 081h,004h,083h,009h,0B0h,080h,001h,0B0h,004h,088h,004h,0A8h,008h,0A8h,084h ;B000

db010    label     byte                     ; 34 ?
db 081h,004h,083h,018h,0B0h,080h,010h,0B0h,004h,0CCh,004h,0ECh,008h,0ECh,084h

db01f    label     byte                     ; 35 ?
db 081h ;B010
db 004h,080h,0E2h,0AEh

db024    label     byte                     ; 36 ?
db 081h,004h,083h,02Ch,0B0h,080h,024h,0B0h,004h,0C4h,004h,0E4h ;B020
db 008h,0E4h,084h

db033    label     byte                     ; 37 ?
db 081h,004h,083h,03Bh,0B0h,080h,033h,0B0h,004h,080h,004h,0A0h,008h ;B030
db 0A0h,084h

db042    label     byte                     ; 38 ?
db 081h,004h,083h,04Ah,0B0h,080h,042h,0B0h,004h,0C0h,004h,0E4h,008h,0E4h ;B040
db 084h,004h,0C8h,00Ah,040h,009h,0C8h,004h,040h,00Bh,0C8h,003h,088h,002h,0C8h,007h ;B050
db 0A8h,002h,0CCh,003h,088h,00Bh,0CCh,004h,044h,009h,0CCh,00Ah,044h,004h,0CCh,084h ;B060
db 003h,0C8h,004h,040h,005h,0C8h,004h,040h,002h,0C8h,002h,040h,009h,0C8h,009h,0A8h ;B070
db 009h,0CCh,002h,044h,002h,0CCh,004h,044h,005h,0CCh,004h,044h,003h,0CCh,084h,002h ;B080
db 0C8h,003h,040h,002h,0C8h,002h,040h,003h,0C8h,002h,040h,005h,0C8h,006h,0A8h,005h ;B090
db 0CCh,002h,044h,003h,0CCh,002h,044h,002h,0CCh,003h,044h,002h,0CCh,084h,002h,0C8h ;B0A0
db 002h,040h,004h,0C8h,004h,088h,004h,0CCh,002h,044h,002h,0CCh,084h,004h,0C0h,00Ah ;B0B0
db 040h,009h,0C0h,004h,040h,00Bh,0C0h,003h,080h,002h,0C0h,007h,0A0h,002h,0C4h,003h ;B0C0
db 080h,00Bh,0C4h,004h,044h,009h,0C4h,00Ah,044h,004h,0C4h,084h,003h,0C0h,004h,040h ;B0D0
db 005h,0C0h,004h,040h,002h,0C0h,002h,040h,009h,0C0h,009h,0A0h,009h,0C4h,002h,044h ;B0E0
db 002h,0C4h,004h,044h,005h,0C4h,004h,044h,003h,0C4h,084h,002h,0C4h,003h,040h,002h ;B0F0
db 0C0h,002h,040h,003h,0C0h,002h,040h,005h,0C0h,006h,0A0h,005h,0C4h,002h,044h,003h ;B100
db 0C4h,002h,044h,002h,0C4h,003h,044h,002h,0C4h,084h,002h,0C0h,002h,040h,004h,0C0h ;B110
db 004h,080h,004h,0C4h,002h,044h,002h,0C4h,084h,010h,0C8h,010h,0C8h,010h,0EAh,010h ;B120
db 062h,010h,062h,010h,072h,010h,072h,010h,072h,008h,072h,008h,062h,010h,080h,084h ;B130
db 008h,064h,008h,075h,010h,075h,010h,0FDh,010h,0FDh,010h,0ECh,010h,064h,030h,0E4h ;B140
db 082h,010h,0C0h,010h,0C0h,010h,0E2h,010h,062h,010h,062h,010h,072h,010h,072h,010h ;B150
db 072h,008h,072h,008h,062h,010h,088h,084h,008h,064h,008h,075h,010h,075h,010h,0F5h ;B160
db 010h,0F5h,010h,0E4h,010h,064h,030h,0ECh,082h                                    ;B170

db179    db        003h,064h,001h,0C4h,080h,084h,0B1h ;B170
db180    db        003h,044h,001h,0C4h
db184    db        003h,044h,001h,0C4h,084h,003h,064h,001h,0CCh,080h,094h,0B1h ;B180
db 003h,044h,001h,0CCh,003h,044h,001h,0CCh,084h,000h,000h,000h,000h,000h           ;B190
.LIST

db19e    db        0                        ; table
db19f    db        0,0,4,0,4,0,0f8h,8,4,0f0h,0,0,0fch,10h,8,0,0f0h,0f8h,10h
         db        8,4,0e0h,0,0,0fch,20h,8,0e0h,0f2h,20h,0f8h

db1be    db        1ah,1ah,0ch,7,3,2,1,0,0  ; table
db1c7    db        0                        ; number of picture to display
db1c8    db        0                        ; position of picture to display X
db1c9    db        0                        ; line Y to display of picture
         db        6 dup(0)

db1d0    label     byte                     ; title picture
         ; (70 of byte to ends of picture is approximately of superfluous - do not display itself)
.XLIST
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;B1D0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;B1E0
db 000h,002h,0AAh,0A8h,000h,000h,000h,02Ah,0AAh,0AAh,000h,000h,000h,00Ah,0AAh,0AAh ;B1F0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,02Ah,0AAh,0AAh ;B200
db 0AAh,0A0h,0AAh,0AAh,0AAh,002h,0AAh,0AAh,0A8h,000h,0AAh,0AAh,0A8h,002h,0AAh,0AAh ;B210
db 080h,0AAh,0A0h,000h,00Ah,0AAh,0AAh,0AAh,0AAh,0AAh,000h,000h,0AAh,0AAh,0AAh,0A0h ;B220
db 000h,002h,0AAh,0AAh,0AAh,0A0h,000h,002h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A0h ;B230
db 000h,000h,0AAh,0A8h,000h,000h,000h,000h,0AAh,0AAh,0AAh,0AAh,0A0h,0AAh,0AAh,0AAh ;B240
db 002h,0AAh,0AAh,0A8h,02Ah,0AAh,0AAh,0AAh,082h,0AAh,0AAh,082h,0AAh,0A8h,000h,00Ah ;B250
db 0AAh,0AAh,0AAh,0AAh,0AAh,080h,00Ah,0AAh,0AAh,0AAh,0AAh,000h,02Ah,0AAh,0AAh,0AAh ;B260
db 0AAh,000h,02Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,000h,00Ah,0AAh,0A8h,000h ;B270
db 000h,000h,002h,0AAh,0AAh,0AAh,0AAh,0A8h,0AAh,0AAh,0AAh,002h,0AAh,0AAh,0A8h,0AAh ;B280
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,08Ah,0BFh,0AAh,000h,00Ah,0AAh,0AAh,0AAh,0AAh,0AAh ;B290
db 0A8h,02Ah,0AAh,0FFh,0EAh,0AAh,0A2h,0AAh,0AFh,0FFh,0FAh,0AAh,0AAh,0AAh,0BFh,0FFh ;B2A0
db 0FAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A0h,02Ah,0AAh,0AAh,000h,000h,000h,00Ah,0AFh,0FFh ;B2B0
db 0FFh,0FAh,0A8h,0AFh,0FFh,0EAh,002h,0AFh,0FFh,0EAh,0AAh,0BFh,0FFh,0FFh,0ABh,0FFh ;B2C0
db 0FAh,0AAh,0BBh,0EAh,080h,00Ah,0BFh,0FFh,0FFh,0FFh,0FAh,0AAh,0AAh,0BFh,0EAh,0FFh ;B2D0
db 0AAh,0AAh,0AAh,0FEh,0AAh,0BFh,0EAh,0AAh,0ABh,0FAh,0AAh,0BEh,0FFh,0FFh,0FFh,0FFh ;B2E0
db 0EAh,0A0h,0AAh,0BFh,0AAh,000h,000h,000h,02Ah,0BEh,0AAh,0AAh,0BFh,0AAh,0AEh,0AAh ;B2F0
db 0EAh,002h,0AEh,0AAh,0EAh,0ABh,0FAh,0AAh,0ABh,0EBh,0AAh,0BAh,0AAh,0FAh,0FAh,0A0h ;B300
db 00Ah,0BAh,0AAh,0AAh,0AAh,0BEh,0AAh,0ABh,0FAh,0AAh,0ABh,0FAh,0AAh,0AFh,0EAh,0AAh ;B310
db 0AAh,0FAh,0AAh,0AFh,0AAh,0AAh,0AFh,0EAh,0AAh,0AAh,0AAh,0FAh,0AAh,0ABh,0FBh,0EAh ;B320
db 080h,000h,000h,0AAh,0FAh,0AAh,0AAh,0ABh,0EAh,0AEh,0AAh,0EAh,002h,0AEh,0AAh,0EAh ;B330
db 0AFh,0AAh,0AAh,0AAh,0FBh,0AAh,0BAh,0ABh,0EAh,0BEh,0A8h,00Ah,0BAh,0AAh,0AAh,0AAh ;B340
db 0AFh,0AAh,0AFh,0AAh,0AAh,0AAh,0BEh,0AAh,0BEh,0AAh,0AAh,0ABh,0EAh,0AAh,0FEh,0AAh ;B350
db 0AAh,0ABh,0EAh,0AAh,0AAh,0AAh,0BEh,0AAh,0AFh,0AAh,0FAh,080h,000h,002h,0ABh,0EAh ;B360
db 0AAh,0AAh,0AAh,0FAh,0AEh,0AAh,0EAh,002h,0AEh,0AAh,0EAh,0FEh,0AAh,0AAh,0AAh,0BFh ;B370
db 0AAh,0BAh,0AFh,0AAh,0FAh,0A0h,00Ah,0BAh,0AAh,0AAh,0AAh,0ABh,0EAh,0BEh,0AAh,0AAh ;B380
db 0AAh,0AFh,0AAh,0FAh,0AAh,0FFh,0FFh,0AAh,0ABh,0EAh,0AAh,0AAh,0AAh,0EAh,0AAh,0AAh ;B390
db 0AAh,0AFh,0AAh,0BEh,0AAh,0BAh,080h,000h,00Ah,0AFh,0AAh,0FFh,0FAh,0AAh,0BEh,0AEh ;B3A0
db 0AAh,0EAh,002h,0AEh,0AAh,0EBh,0EAh,0AAh,0FFh,0FEh,0AFh,0AAh,0BAh,0BEh,0ABh,0EAh ;B3B0
db 0A0h,00Ah,0BAh,0ABh,0FFh,0EAh,0AAh,0FBh,0FAh,0AFh,0FFh,0FAh,0ABh,0EBh,0EAh,0AFh ;B3C0
db 0EAh,0BEh,0AAh,0AFh,0AAh,0AFh,0FFh,0FAh,0EAh,0AFh,0FFh,0EAh,0ABh,0EAh,0FAh,0AAh ;B3D0
db 0FAh,080h,000h,02Ah,0BEh,0AAh,0EAh,0BFh,0AAh,0AFh,0AEh,0AAh,0EAh,002h,0AEh,0AAh ;B3E0
db 0EFh,0AAh,0AFh,0EAh,0AFh,0ABh,0AAh,0BAh,0FAh,0AFh,0AAh,080h,00Ah,0BAh,0ABh,0AAh ;B3F0
db 0FAh,0AAh,0BBh,0AAh,0BEh,0AAh,0BEh,0AAh,0FFh,0AAh,0BEh,0AAh,0AAh,0AAh,0AEh,0AAh ;B400
db 0BEh,0AAh,0BEh,0EAh,0AEh,0AAh,0FEh,0AAh,0EBh,0EAh,0ABh,0EAh,080h,000h,0AAh,0FEh ;B410
db 0AAh,0EAh,0ABh,0EAh,0ABh,0EEh,0AAh,0EAh,002h,0AEh,0AAh,0FEh,0AAh,0FEh,0AAh,0ABh ;B420
db 0EBh,0AAh,0BBh,0EAh,0BEh,0AAh,000h,00Ah,0BAh,0ABh,0AAh,0BEh,0AAh,0BFh,0AAh,0FAh ;B430
db 0AAh,0AFh,0AAh,0BEh,0AAh,0FAh,0AAh,0AAh,0AAh,0BEh,0ABh,0FAh,0AAh,0AFh,0EAh,0AEh ;B440
db 0AAh,0AEh,0AAh,0EBh,0AAh,0AFh,0AAh,080h,000h,00Ah,0AEh,0AAh,0E8h,0AAh,0EAh,0AAh ;B450
db 0EEh,0AAh,0EAh,002h,0AEh,0AAh,0EAh,0ABh,0EAh,0AAh,0AAh,0FFh,0AAh,0BBh,0AAh,0FAh ;B460
db 0A8h,000h,00Ah,0BAh,0ABh,0A2h,0AEh,0AAh,0BAh,0ABh,0EAh,0AAh,0ABh,0EAh,0AAh,0ABh ;B470
db 0EAh,080h,02Ah,0AAh,0BAh,0ABh,0AAh,0AAh,0AAh,0EAh,0AEh,082h,0AEh,0AAh,0EFh,0AAh ;B480
db 0BEh,0AAh,000h,000h,002h,0AEh,0AAh,0E8h,00Ah,0EAh,0AAh,0EEh,0AAh,0EAh,002h,0AEh ;B490
db 0AAh,0EAh,0AFh,0AAh,000h,02Ah,0ABh,0AAh,0BFh,0ABh,0EAh,0A0h,000h,00Ah,0BAh,0ABh ;B4A0
db 0A0h,0AEh,0AAh,0BAh,0ABh,0AAh,000h,0AAh,0EAh,0AAh,0AFh,0AAh,000h,000h,0AAh,0FAh ;B4B0
db 0AFh,0A8h,000h,0AAh,0EAh,0AEh,080h,0AEh,0AAh,0EEh,0AAh,0FAh,0A8h,000h,000h,002h ;B4C0
db 0AEh,0AAh,0E8h,00Ah,0EAh,0AAh,0EEh,0AAh,0EAh,002h,0AEh,0AAh,0EAh,0AEh,0A8h,000h ;B4D0
db 00Ah,0ABh,0AAh,0AAh,0ABh,0AAh,080h,000h,00Ah,0BAh,0ABh,0A0h,0AEh,0AAh,0BAh,0ABh ;B4E0
db 0A8h,000h,02Ah,0EAh,0AAh,0AEh,0A8h,02Ah,0AAh,0AAh,0EAh,0AEh,0A0h,000h,02Ah,0EAh ;B4F0
db 0AEh,082h,0AEh,0AAh,0EEh,0AAh,0FAh,0A0h,000h,000h,002h,0AFh,0FFh,0E8h,00Ah,0FFh ;B500
db 0FFh,0FFh,0FFh,0EAh,002h,0AFh,0FFh,0FFh,0FEh,0A0h,000h,000h,0ABh,0FFh,0FFh,0FFh ;B510
db 0AAh,000h,000h,00Ah,0BFh,0FFh,0A2h,0BFh,0FFh,0FFh,0FFh,0A8h,000h,02Ah,0FFh,0FFh ;B520
db 0FEh,0A0h,02Ah,0AAh,0ABh,0FFh,0FEh,0AAh,0AAh,0AAh,0FFh,0FEh,08Ah,0BFh,0FFh,0FFh ;B530
db 0FFh,0EAh,080h,000h,000h,002h,0AEh,0AAh,0E8h,00Ah,0EAh,0AAh,0EEh,0AAh,0EAh,002h ;B540
db 0AEh,0AAh,0EAh,0AEh,0A0h,000h,000h,0ABh,0AAh,0AAh,0BEh,0A8h,000h,000h,00Ah,0BAh ;B550
db 0ABh,0AAh,0FAh,0ABh,0BAh,0ABh,0A8h,000h,02Ah,0EAh,0AAh,0AEh,0A0h,02Ah,0AAh,0ABh ;B560
db 0AAh,0AEh,0AAh,0AAh,0AAh,0EAh,0AEh,0AAh,0FAh,0ABh,0BAh,0AAh,0EAh,000h,000h,000h ;B570
db 002h,0AFh,0FFh,0E8h,00Ah,0FFh,0FFh,0FFh,0FFh,0EAh,002h,0AFh,0FFh,0FFh,0FEh,0A0h ;B580
db 000h,000h,0ABh,0FFh,0FFh,0FAh,0A8h,000h,000h,00Ah,0BFh,0FFh,0ABh,0FFh,0FFh,0BFh ;B590
db 0FFh,0A8h,000h,02Ah,0FFh,0FFh,0FEh,0A0h,02Ah,0FFh,0FBh,0FFh,0FFh,0FFh,0FFh,0FAh ;B5A0
db 0FFh,0FEh,0ABh,0FFh,0FFh,0BFh,0FFh,0EAh,000h,000h,000h,002h,0AEh,0AAh,0E8h,02Bh ;B5B0
db 0EAh,0AAh,0EEh,0AAh,0EAh,002h,0AEh,0AAh,0EAh,0AEh,0A0h,000h,000h,0ABh,0AAh,0AAh ;B5C0
db 0BEh,0AAh,000h,000h,00Ah,0BAh,0ABh,0AFh,0AAh,0BEh,0BAh,0ABh,0A8h,000h,02Ah,0EAh ;B5D0
db 0AAh,0AEh,0A0h,02Ah,0EAh,0BBh,0AAh,0AAh,0AAh,0AAh,0BAh,0EAh,0AEh,0AEh,0AAh,0BEh ;B5E0
db 0BAh,0AAh,0EAh,000h,000h,000h,002h,0AFh,0FFh,0E8h,0ABh,0FFh,0FFh,0FFh,0FFh,0EAh ;B5F0
db 002h,0AFh,0FFh,0FFh,0FEh,0A0h,000h,000h,0ABh,0FFh,0FFh,0FFh,0EAh,080h,000h,00Ah ;B600
db 0BFh,0FFh,0FFh,0FFh,0FAh,0BFh,0FFh,0AAh,000h,0AAh,0FFh,0FFh,0FEh,0A0h,02Ah,0FFh ;B610
db 0FBh,0FFh,0FFh,0FFh,0FFh,0FAh,0FFh,0FFh,0FFh,0FFh,0FAh,0BFh,0FFh,0EAh,080h,000h ;B620
db 000h,002h,0AEh,0AAh,0EAh,0AFh,0AAh,0AAh,0EEh,0AAh,0EAh,00Ah,0AEh,0AAh,0EAh,0AEh ;B630
db 0A0h,000h,00Ah,0ABh,0AAh,0BAh,0AAh,0FAh,0A0h,000h,00Ah,0BAh,0AAh,0AAh,0ABh,0EAh ;B640
db 0BAh,0ABh,0AAh,002h,0ABh,0EAh,0AAh,0AEh,0A8h,02Ah,0EAh,0BBh,0AAh,0AAh,0AAh,0AAh ;B650
db 0BAh,0EAh,0AAh,0AAh,0AFh,0AAh,0BEh,0AAh,0FAh,0A0h,000h,000h,002h,0AFh,0FFh,0EAh ;B660
db 0AFh,0FFh,0FFh,0FFh,0FFh,0EAh,08Ah,0AFh,0FFh,0FFh,0FEh,0A8h,000h,02Ah,0ABh,0FFh ;B670
db 0FEh,0AAh,0BEh,0A8h,000h,00Ah,0BFh,0FFh,0FFh,0FFh,0AAh,0BFh,0FFh,0EAh,0AAh,0AFh ;B680
db 0FFh,0FFh,0FEh,0A8h,02Ah,0FFh,0FBh,0FFh,0FFh,0FFh,0FFh,0FAh,0FFh,0FFh,0FFh,0FEh ;B690
db 0AAh,0AFh,0FFh,0FAh,0A8h,000h,000h,002h,0AEh,0AAh,0FFh,0FEh,0AAh,0ABh,0EEh,0AAh ;B6A0
db 0FAh,0AAh,0BEh,0AAh,0EAh,0AFh,0AAh,0AAh,0AAh,0ABh,0AAh,0BBh,0AAh,0AFh,0AAh,000h ;B6B0
db 00Ah,0BAh,0ABh,0FEh,0ABh,0AAh,0AEh,0AAh,0FAh,0AAh,0BEh,0AAh,0AAh,0AFh,0AAh,02Ah ;B6C0
db 0EAh,0BAh,0EAh,0BEh,0AAh,0AAh,0AAh,0EAh,0AFh,0EAh,0AEh,0AAh,0AEh,0AAh,0BEh,0A8h ;B6D0
db 000h,000h,002h,0AEh,0AAh,0AAh,0AAh,0AAh,0AFh,0AEh,0AAh,0BAh,0AAh,0FAh,0AAh,0FAh ;B6E0
db 0ABh,0EAh,0AAh,0AAh,0FFh,0AAh,0BAh,0EAh,0ABh,0EAh,080h,00Ah,0BAh,0ABh,0AFh,0ABh ;B6F0
db 0EAh,0AFh,0AAh,0BEh,0AAh,0FAh,0AAh,0FEh,0ABh,0EAh,0AAh,0EAh,0BAh,0FAh,0AEh,0AAh ;B700
db 0AAh,0AAh,0EAh,0AEh,0FAh,0AFh,0AAh,0AFh,0AAh,0AEh,0A8h,000h,000h,002h,0AEh,0AAh ;B710
db 0AAh,0AAh,0AAh,0BEh,0AEh,0AAh,0BEh,0AFh,0EAh,0AAh,0FEh,0AAh,0FEh,0AAh,0BFh,0EAh ;B720
db 0AAh,0BAh,0BAh,0AAh,0FAh,0A0h,00Ah,0BAh,0ABh,0ABh,0EAh,0FAh,0ABh,0AAh,0AFh,0FFh ;B730
db 0EAh,0ABh,0EFh,0AAh,0FAh,0AAh,0EAh,0BAh,0BAh,0AEh,0A0h,000h,0AAh,0EAh,0AEh,0BEh ;B740
db 0ABh,0EAh,0ABh,0AAh,0AFh,0AAh,000h,000h,002h,0AEh,0AAh,0AAh,0AAh,0AAh,0BEh,0AEh ;B750
db 0AAh,0AFh,0FEh,0AAh,0AAh,0EEh,0AAh,0AFh,0FFh,0FAh,0AAh,0AAh,0BAh,0AEh,0AAh,0BEh ;B760
db 0A0h,00Ah,0BAh,0ABh,0AAh,0FAh,0BEh,0ABh,0EAh,0AAh,0AAh,0AAh,0AFh,0ABh,0EAh,0BEh ;B770
db 0AAh,0EAh,0BAh,0BAh,0AFh,0AAh,00Ah,0AAh,0EAh,0AEh,0AFh,0AAh,0FAh,0ABh,0EAh,0ABh ;B780
db 0EAh,000h,000h,002h,0AEh,0AAh,0BFh,0FFh,0AAh,0AFh,0AFh,0AAh,0AAh,0AAh,0FEh,0AAh ;B790
db 0EFh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0BAh,0ABh,0AAh,0AEh,0A8h,00Ah,0BAh,0ABh,0AAh ;B7A0
db 0BEh,0AFh,0AAh,0FAh,0AAh,0AAh,0AAh,0BEh,0AAh,0EAh,0AFh,0EAh,0EAh,0BAh,0BEh,0ABh ;B7B0
db 0EAh,0AAh,0FFh,0EAh,0AEh,0ABh,0AAh,0BEh,0AAh,0EAh,0AAh,0FAh,080h,000h,002h,0AEh ;B7C0
db 0AAh,0FAh,0ABh,0FAh,0ABh,0EBh,0EAh,0AAh,0ABh,0EEh,0AAh,0EBh,0EAh,0AAh,0AAh,0AAh ;B7D0
db 0AAh,0AAh,0BAh,0AAh,0EAh,0AEh,0A8h,00Ah,0BAh,0ABh,0AAh,0AFh,0ABh,0EAh,0BEh,0AAh ;B7E0
db 0AAh,0AAh,0FAh,0AAh,0FAh,0AAh,0FFh,0EAh,0BAh,0AEh,0AAh,0FEh,0AFh,0EAh,0EAh,0AEh ;B7F0
db 0ABh,0EAh,0AFh,0AAh,0FAh,0AAh,0BAh,080h,000h,002h,0AEh,0AAh,0EAh,0AAh,0BEh,0AAh ;B800
db 0FAh,0FAh,0AAh,0BFh,0AEh,0AAh,0EAh,0FEh,0AAh,0AAh,0AAh,0FFh,0AAh,0BAh,08Ah,0BAh ;B810
db 0BEh,0A0h,00Ah,0BAh,0ABh,0A8h,0ABh,0EAh,0FAh,0AFh,0AAh,0AAh,0AFh,0EAh,0AAh,0BEh ;B820
db 0AAh,0AAh,0AAh,0BAh,0AFh,0AAh,0AFh,0FEh,0AAh,0EAh,0AEh,0AAh,0FAh,0ABh,0EAh,0BAh ;B830
db 0AAh,0BAh,0A0h,000h,002h,0AEh,0AAh,0EAh,00Ah,0AFh,0AAh,0BAh,0BFh,0ABh,0FAh,0AEh ;B840
db 0AAh,0EAh,0AFh,0EAh,0AAh,0FFh,0EBh,0AAh,0BAh,082h,0AFh,0FAh,080h,00Ah,0BAh,0ABh ;B850
db 0A8h,02Ah,0FFh,0FEh,0ABh,0FFh,0FFh,0FEh,0AAh,0AAh,0AFh,0EAh,0AAh,0AAh,0BAh,0ABh ;B860
db 0EAh,0AAh,0AAh,0AAh,0EAh,0AEh,0AAh,0BEh,0AAh,0FAh,0BEh,0AAh,0BEh,0A0h,000h,002h ;B870
db 0AEh,0AAh,0E8h,000h,0ABh,0AAh,0BAh,0ABh,0FFh,0AAh,0AFh,0FFh,0EAh,0AAh,0FFh,0FFh ;B880
db 0EAh,0ABh,0FFh,0FAh,080h,0ABh,0EAh,000h,00Ah,0BFh,0FFh,0A8h,00Ah,0AAh,0AAh,0AAh ;B890
db 0AAh,0AAh,0AAh,0AAh,02Ah,0AAh,0FEh,0AAh,0AAh,0BAh,0AAh,0FEh,0AAh,0AAh,0BFh,0FFh ;B8A0
db 0FEh,0AAh,0AFh,0AAh,0BEh,0AFh,0AAh,0AEh,0A0h,000h,002h,0AEh,0AAh,0E8h,000h,02Bh ;B8B0
db 0AAh,0BEh,0AAh,0AAh,0AAh,02Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h ;B8C0
db 02Ah,0A8h,000h,00Ah,0AAh,0AAh,0A8h,002h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A0h,00Ah ;B8D0
db 0AAh,0AFh,0FAh,0AAh,0BAh,0AAh,0AFh,0FAh,0ABh,0FAh,0AAh,0AAh,0A2h,0ABh,0EAh,0AFh ;B8E0
db 0ABh,0AAh,0AEh,0A0h,000h,002h,0AEh,0AAh,0E8h,000h,02Bh,0AAh,0AEh,0AAh,0AAh,0A8h ;B8F0
db 02Ah,0AAh,0AAh,00Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h,00Ah,0A0h,000h,00Ah,0AAh ;B900
db 0AAh,0A8h,000h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h,000h,0AAh,0AAh,0BFh,0FFh,0FAh ;B910
db 08Ah,0AAh,0BFh,0FFh,0AAh,0AAh,0AAh,0A0h,0AAh,0FFh,0FFh,0EBh,0AAh,0AEh,0A0h,000h ;B920
db 002h,0AEh,0AAh,0E8h,000h,02Bh,0AAh,0AEh,0A2h,0AAh,000h,02Ah,0AAh,0AAh,000h,0AAh ;B930
db 0AAh,0A8h,002h,0AAh,0AAh,080h,002h,080h,000h,00Ah,0AAh,0AAh,0A8h,000h,02Ah,0AAh ;B940
db 0AAh,00Ah,0AAh,0A8h,000h,000h,00Ah,0AAh,0AAh,0AAh,0AAh,082h,0AAh,0AAh,0AAh,0AAh ;B950
db 0AAh,0AAh,0A0h,02Ah,0AAh,0AAh,0ABh,0AAh,0AEh,0A0h,000h,002h,0AEh,0AAh,0E8h,000h ;B960
db 02Bh,0AAh,0AEh,0A0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;B970
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;B980
db 000h,000h,0AAh,0AAh,0AAh,0AAh,080h,0AAh,0AAh,0AAh,0AAh,080h,000h,000h,00Ah,0AAh ;B990
db 0AAh,0ABh,0AAh,0AEh,0A0h,000h,002h,0AEh,0AAh,0E8h,000h,02Bh,0AAh,0AEh,0A0h,000h ;B9A0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;B9B0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00Ah,0AAh,0AAh ;B9C0
db 0AAh,080h,002h,0AAh,0AAh,080h,000h,000h,000h,002h,0AAh,0AAh,0ABh,0AAh,0AEh,0A0h ;B9D0
db 000h,002h,0AEh,0AAh,0E8h,000h,02Bh,0AAh,0AEh,0A0h,000h,000h,000h,000h,000h,000h ;B9E0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;B9F0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BA00
db 000h,000h,000h,000h,000h,000h,000h,0ABh,0AAh,0AEh,0A0h,000h,002h,0AEh,0AAh,0E8h ;BA10
db 000h,0ABh,0AAh,0BEh,0A0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BA20
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BA30
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BA40
db 000h,000h,0ABh,0AAh,0BEh,0A0h,000h,002h,0AEh,0AAh,0E8h,002h,0AFh,0AAh,0BAh,0A0h ;BA50
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BA60
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BA70
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ABh,0AAh,0BAh ;BA80
db 0A0h,000h,002h,0AEh,0AAh,0E8h,00Ah,0BEh,0AAh,0FAh,0A0h,000h,02Ah,0AAh,0AAh,0AAh ;BA90
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BAA0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BAB0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0A0h,000h,000h,0ABh,0AAh,0BAh,0A0h,000h,002h,0AEh,0AAh ;BAC0
db 0EAh,0AAh,0EAh,0AAh,0EAh,080h,000h,00Ah,0ABh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh ;BAD0
db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh ;BAE0
db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0AAh ;BAF0
db 080h,000h,000h,0AFh,0AAh,0BAh,080h,000h,002h,0AEh,0AAh,0EAh,0AFh,0EAh,0ABh,0EAh ;BB00
db 080h,000h,002h,0ABh,000h,000h,000h,055h,050h,050h,000h,015h,000h,054h,004h,015h ;BB10
db 054h,015h,055h,040h,000h,000h,000h,000h,000h,000h,001h,055h,055h,055h,001h,055h ;BB20
db 050h,005h,055h,040h,054h,000h,054h,000h,000h,003h,0AAh,000h,000h,002h,0AEh,0AAh ;BB30
db 0FAh,080h,000h,002h,0AEh,0AAh,0FFh,0FEh,0AAh,0ABh,0AAh,000h,000h,000h,0ABh,0F0h ;BB40
db 000h,000h,050h,050h,050h,000h,051h,040h,055h,004h,014h,000h,000h,050h,000h,000h ;BB50
db 000h,000h,000h,000h,000h,001h,000h,005h,050h,005h,040h,054h,015h,001h,050h,055h ;BB60
db 001h,054h,000h,000h,03Fh,0A8h,000h,000h,002h,0AEh,0AAh,0EAh,080h,000h,002h,0AEh ;BB70
db 0AAh,0AAh,0AAh,0AAh,0BFh,0AAh,000h,000h,000h,00Ah,0BCh,000h,000h,050h,050h,050h ;BB80
db 001h,051h,050h,051h,044h,015h,054h,000h,050h,000h,015h,055h,054h,055h,055h,050h ;BB90
db 000h,000h,055h,040h,005h,000h,014h,014h,000h,050h,051h,045h,014h,000h,000h,0FAh ;BBA0
db 080h,000h,000h,002h,0BEh,0AAh,0EAh,000h,000h,002h,0AEh,0AAh,0AAh,0AAh,0AAh,0FAh ;BBB0
db 0A8h,000h,000h,000h,00Ah,0AFh,0F0h,000h,055h,050h,050h,001h,040h,050h,050h,054h ;BBC0
db 014h,000h,000h,050h,000h,015h,000h,054h,054h,000h,000h,000h,005h,054h,000h,005h ;BBD0
db 000h,014h,014h,000h,050h,050h,054h,014h,000h,03Fh,0EAh,080h,000h,000h,00Ah,0BAh ;BBE0
db 0ABh,0EAh,000h,000h,002h,0AEh,0AAh,0AAh,0AAh,0BFh,0EAh,0A0h,000h,000h,000h,002h ;BBF0
db 0AAh,0C0h,000h,050h,000h,050h,001h,055h,050h,050h,014h,015h,054h,000h,050h,000h ;BC00
db 015h,000h,054h,055h,055h,000h,000h,015h,040h,001h,005h,040h,054h,015h,001h,050h ;BC10
db 050h,010h,014h,000h,00Eh,0AAh,000h,000h,000h,00Ah,0FAh,0ABh,0AAh,000h,000h,002h ;BC20
db 0AFh,0FFh,0FFh,0FFh,0FAh,0AAh,080h,000h,000h,000h,000h,00Ah,0FCh,000h,050h,000h ;BC30
db 055h,041h,040h,050h,050h,004h,015h,054h,000h,050h,000h,015h,055h,054h,054h,000h ;BC40
db 000h,001h,055h,055h,055h,001h,055h,050h,005h,055h,040h,050h,000h,014h,000h,0FEh ;BC50
db 080h,000h,000h,000h,02Ah,0EAh,0AFh,0A8h,000h,000h,002h,0AAh,0AAh,0AAh,0AAh,0AAh ;BC60
db 0AAh,000h,000h,000h,000h,000h,002h,0AFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh ;BC70
db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh ;BC80
db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0EAh,000h,000h,000h,000h,0ABh ;BC90
db 0EAh,0AEh,0A8h,000h,000h,002h,0AAh,0AAh,0AAh,0AAh,0AAh,0A0h,000h,000h,000h,000h ;BCA0
db 000h,002h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BCB0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BCC0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,000h,000h,000h,000h,0AFh,0AAh,0BEh,0A0h,000h,000h ;BCD0
db 002h,0AAh,0AAh,0AAh,0AAh,0AAh,080h,000h,000h,000h,000h,000h,000h,02Ah,0AAh,0AAh ;BCE0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BCF0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BD00
db 0A0h,000h,000h,000h,002h,0BEh,0AAh,0BAh,0A0h,000h,000h,000h,000h,000h,000h,000h ;BD10
db 000h,000h,000h,000h,000h,000h,000h,000h,00Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BD20
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BD30
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h,000h,000h,000h,00Ah ;BD40
db 0BAh,0AAh,0FAh,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BD50
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0AAh ;BD60
db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FAh,0A0h,000h,000h,000h,000h,000h ;BD70
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,02Ah,0FAh,0ABh,0EAh,080h,000h ;BD80
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BD90
db 000h,00Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0BFh,0EAh,0AAh,0AAh,0AAh ;BDA0
db 0AAh,0AAh,0AAh,0BFh,0EAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h,000h ;BDB0
db 000h,000h,000h,000h,000h,0ABh,0EAh,0AFh,0AAh,000h,000h,000h,000h,000h,000h,000h ;BDC0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00Ah,0AAh,0AAh,0AAh ;BDD0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0ABh,0EAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0BEh,0AAh ;BDE0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h,000h,000h,000h,000h,000h,002h ;BDF0
db 0AFh,0AAh,0AEh,0A8h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BE00
db 000h,000h,000h,000h,000h,000h,000h,002h,0AAh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh ;BE10
db 0AAh,0ABh,0FFh,0AAh,0AAh,0AAh,0AAh,0AAh,0AFh,0FEh,0AAh,0AFh,0FFh,0FFh,0FFh,0FFh ;BE20
db 0FFh,0FFh,0FEh,0AAh,000h,000h,000h,000h,000h,000h,00Ah,0BEh,0AAh,0BEh,0A8h,000h ;BE30
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BE40
db 000h,000h,000h,02Ah,0AFh,0EAh,0AAh,0AAh,0AAh,0AAh,0ABh,0AAh,0AAh,0ABh,0AAh,0AAh ;BE50
db 0AAh,0AAh,0AAh,0AEh,0AAh,0AAh,0AEh,0AAh,0AAh,0AAh,0AAh,0AAh,0AFh,0EAh,0A0h,000h ;BE60
db 000h,000h,000h,000h,000h,02Ah,0FAh,0AAh,0BAh,0A0h,000h,000h,000h,000h,000h,000h ;BE70
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00Ah,0ABh ;BE80
db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FAh,0AAh,0BFh,0AAh,0AAh,0AAh,0AAh,0AAh,0AFh,0EAh ;BE90
db 0AAh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0AAh,080h,000h,000h,000h,000h,000h,000h ;BEA0
db 0ABh,0FFh,0FFh,0FAh,0A0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BEB0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,0AAh,0BFh,0FFh,0FAh,0AAh,0AAh ;BEC0
db 0AAh,0FEh,0AAh,0AFh,0AAh,0AAh,0AAh,0AAh,0AAh,0AFh,0AAh,0ABh,0FAh,0AAh,0AAh,0AAh ;BED0
db 0FFh,0FFh,0FAh,0AAh,000h,000h,000h,000h,000h,000h,002h,0AAh,0AAh,0AAh,0AAh,080h ;BEE0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BEF0
db 000h,000h,000h,000h,000h,0AAh,0AFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0AAh,0ABh,0EAh ;BF00
db 0AAh,0AAh,0AAh,0AAh,0BEh,0AAh,0AFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0EAh,0A8h,000h ;BF10
db 000h,000h,000h,000h,000h,002h,0AAh,0AAh,0AAh,0A8h,000h,000h,000h,000h,000h,000h ;BF20
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BF30
db 02Ah,0ABh,0FFh,0FFh,0FFh,0AAh,0AAh,0ABh,0EAh,0AAh,0FFh,0FFh,0FFh,0FFh,0FFh,0FAh ;BF40
db 0AAh,0BEh,0AAh,0AAh,0AFh,0FFh,0FFh,0FFh,0AAh,0A0h,000h,000h,000h,000h,000h,000h ;BF50
db 000h,0AAh,0AAh,0AAh,0A8h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BF60
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00Ah,0AAh,0BFh,0FFh,0FFh ;BF70
db 0FFh,0FFh,0FFh,0FAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0FFh,0FFh,0FFh,0FFh ;BF80
db 0FFh,0FFh,0FEh,0AAh,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BF90
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BFA0
db 000h,000h,000h,000h,000h,000h,002h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BFB0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,000h ;BFC0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BFD0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;BFE0
db 000h,000h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;BFF0
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A8h,000h,000h,000h,000h,000h,000h ;C000
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;C010
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00Ah,0AAh,0AAh ;C020
db 0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh ;C030
db 0AAh,0AAh,0AAh,0AAh,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;C040
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;C050
.LIST

dc060    dw        0                        ; pointer melody (address)
dc062    dw        0                        ; priority running melody
dc064    dw        0                        ; counter of length of tone
dc066    label     word                     ; table of addresses of melody
         dw        dc07e                    ; 0
         dw        dc0a0                    ; 1 firing
         dw        dc0b2                    ; 2
         dw        dc0d8                    ; 3
         dw        dc0e2                    ; 4
         dw        dc0ec                    ; 5
         dw        dc0fa                    ; 6 occurred fuel
         dw        dc104                    ; 7
         dw        dc11a                    ; 8 passing by gate
         dw        dc130                    ; 9
         dw        dc188                    ; 10
         dw        dc1ce                    ; 11

dc07e    dw        100,7d0h,1,1f40h,1,2710h,1,1f40h,1,2710h,1,1f40h,1,2710h,1,0,0
                                            ; 1: firing
dc0a0    dw        100,1f40h,1,2710h,1,2ee0h,1,0,0

dc0b2    dw        100,7530h,1,2710h,2,9c40h,3,36b0h,4,32c8h,3,2ee0h,2,0ea60h,5,0,0,0,0

dc0d8    dw        90,0d6d8h,4,0,0

dc0e2    dw        90,0c350h,4,0,0

dc0ec    dw        90,1f4h,1,1388h,1,0,0
                                            ; 6: occurred fuel
dc0fa    dw        100,7d0h,3,0,0

dc104    dw        80,3e8h,1,0,1,3e8h,1,0,0,0,0
                                            ; 8: passing by gate
dc11a    dw        80,3e8h,1,320h,1,258h,1,0,0,0,0

dc130    dw        70,2710h,1,2328h,1,1f40h,1,1b58h,1,1770h,1,1388h,1,0fa0h
         dw        1,0bb8h,1,7d0h,1,3e8h,1,1f4h,1,3e8h,1,7d0h,1,0bb8h,1,0fa0h
         dw        1,1388h,1,1770h,1,1b58h,1,1f40h,1,2328h,1,3e8h,0,0

dc188    dw        90,12ch,1,3e8h,1,7d0h,1,1388h,1,4e20h,2,3e8h,1,514h,1,640h
         dw        1,960h,1,15b3h,1,8235h,3,7d0h,1,0fa0h,1,1388h,1,1f40h,1,8235h,3,0,0

dc1ce    dw        90,4e20h,5,7d0h,1,2328h,5,0,0


dc1e0    label     word                     ; picture of entry password (shape)
                                            ;  (dimension 41 of lines * 10 of byte)
db 000h,002h,0AAh,0AAh,0AAh,080h,000h,000h,000h,000h,000h,02Ah,0A0h,000h,02Ah,0AAh ;C1E0
db 080h,000h,000h,000h,000h,0AAh,000h,000h,000h,002h,0A0h,000h,000h,000h,002h,0A0h ;C1F0
db 000h,000h,000h,000h,0AAh,000h,000h,000h,00Ah,080h,000h,000h,000h,000h,00Ah,080h ;C200
db 000h,000h,00Ah,000h,000h,000h,000h,000h,00Ah,080h,000h,000h,00Ah,000h,000h,000h ;C210
db 005h,000h,002h,080h,000h,000h,028h,000h,000h,000h,015h,040h,002h,080h,000h,000h ;C220
db 0A0h,000h,000h,000h,055h,050h,002h,0A0h,000h,000h,0A0h,000h,000h,001h,055h,050h ;C230
db 000h,0A0h,000h,000h,0A0h,000h,000h,015h,055h,054h,000h,0A0h,000h,000h,0A0h,000h ;C240
db 001h,055h,055h,054h,000h,0A0h,000h,000h,0A0h,000h,015h,055h,055h,055h,000h,028h ;C250
db 000h,000h,080h,005h,055h,055h,055h,055h,000h,028h,000h,000h,080h,005h,000h,055h ;C260
db 050h,015h,040h,028h,000h,000h,080h,004h,040h,015h,040h,001h,000h,028h,000h,000h ;C270
db 0A0h,005h,06Ah,055h,058h,025h,040h,00Ah,000h,000h,0A0h,015h,080h,095h,060h,008h ;C280
db 000h,00Ah,000h,000h,0A0h,015h,060h,0D5h,078h,021h,050h,028h,000h,000h,0A0h,015h ;C290
db 055h,066h,055h,055h,050h,028h,000h,000h,0A0h,015h,055h,066h,055h,055h,050h,028h ;C2A0
db 000h,000h,0A0h,015h,0A5h,066h,055h,06Ah,050h,028h,000h,000h,0A9h,055h,059h,066h ;C2B0
db 055h,095h,095h,028h,000h,000h,029h,055h,055h,066h,055h,055h,055h,028h,000h,000h ;C2C0
db 00Ah,055h,055h,066h,095h,055h,054h,0A0h,000h,000h,00Ah,025h,055h,055h,095h,055h ;C2D0
db 060h,0A0h,000h,000h,00Ah,025h,065h,065h,095h,055h,062h,0A8h,000h,000h,00Ah,009h ;C2E0
db 095h,05Ah,055h,0A5h,062h,0A0h,000h,000h,002h,089h,0A5h,055h,055h,059h,06Ah,080h ;C2F0
db 000h,000h,00Ah,089h,055h,055h,056h,099h,08Ah,080h,000h,000h,00Ah,089h,057h,0D5h ;C300
db 07Dh,055h,08Ah,080h,000h,000h,002h,0A9h,057h,0FFh,0F5h,055h,08Ah,000h,000h,000h ;C310
db 000h,0A2h,055h,0FFh,0D5h,055h,08Ah,080h,000h,000h,000h,0A2h,055h,055h,055h,056h ;C320
db 00Ah,080h,000h,000h,000h,0A0h,095h,055h,055h,058h,02Ah,080h,000h,000h,000h,0A0h ;C330
db 025h,055h,055h,058h,02Ah,000h,000h,000h,000h,0A0h,025h,06Ah,055h,060h,02Ah,000h ;C340
db 000h,000h,00Ah,0A0h,009h,095h,095h,080h,0A8h,000h,000h,000h,002h,0A0h,009h,055h ;C350
db 056h,000h,0A0h,000h,000h,000h,002h,080h,002h,055h,058h,002h,080h,000h,000h,000h ;C360
db 002h,080h,000h,0AAh,0A0h,002h,0A0h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;C370

dc380    db        0ah,1,'JOYSTICK CALIBRATION',0ffh  ; text
dc397    db        2,5,'Adjust joystick for neutral position',0ffh ; text
dc3be    db        8,6,'and press trigger button',0ffh  ; text

dc3d9    db        0                        ; top position of joystick
dc3da    db        0                        ; bottom position of joystick
dc3db    db        0                        ; right position of joystick
dc3dc    db        0                        ; left position of joystick
dc3dd    db        10                       ; sensitivity of joystick around of center
         db        0
         db        0

.XLIST
dc3e0    label     byte                     ; picture of factory for of scene 4-7

db 055h,055h,055h,055h,055h,055h,055h,075h,055h,0FDh,055h,055h,055h,055h,055h,055h ;C3E0
db 055h,055h,057h,0BDh,05Eh,0EFh,055h,055h,095h,055h,055h,055h,055h,055h,05Bh,0FBh ;C3F0
db 07Ah,0FEh,0F5h,055h,0F5h,055h,055h,055h,055h,055h,07Eh,0AEh,0AAh,0BFh,0AAh,055h ;C400
db 0AAh,055h,000h,000h,055h,055h,0AAh,0ABh,0AAh,0AAh,0EEh,0A5h,0AAh,0A0h,055h,055h ;C410
db 00Fh,0FEh,082h,0AAh,0AAh,0AAh,0BAh,0A9h,0AAh,086h,011h,055h,052h,0AFh,0C2h,0AAh ;C420
db 0AAh,0AAh,0AAh,0AAh,00Ah,019h,010h,055h,064h,0AAh,083h,0FFh,00Fh,0FFh,0EFh,0BEh ;C430
db 008h,066h,000h,005h,099h,028h,082h,0A0h,050h,0ABh,0EFh,0BEh,022h,0AAh,0AAh,0AAh ;C440
db 0AAh,088h,002h,085h,055h,02Eh,0BAh,0EBh                                         ;C450

dc458    label     byte                     ; picture of factory for of scene 8-11

db 075h,055h,055h,0FDh,055h,055h,055h,055h                                         ;C458
db 055h,055h,055h,075h,055h,0FDh,055h,055h,055h,055h,055h,055h,055h,055h,0FBh,055h ;C460
db 05Fh,0AFh,055h,055h,055h,055h,055h,055h,057h,0BDh,05Eh,0EFh,055h,055h,055h,055h ;C470
db 055h,055h,055h,055h,0EBh,0D5h,0BEh,0EBh,095h,000h,000h,055h,055h,055h,05Bh,0FBh ;C480
db 07Ah,0FEh,0F5h,055h,055h,055h,055h,055h,055h,056h,0BEh,0B6h,0AAh,0AAh,0C0h,055h ;C490
db 055h,001h,055h,055h,07Eh,02Eh,0AAh,0BFh,0AAh,055h,055h,055h,055h,055h,055h,0AFh ;C4A0
db 0AEh,000h,0AAh,0A8h,015h,051h,055h,054h,03Fh,0FFh,0E8h,00Bh,0AAh,0AAh,00Eh,0A5h ;C4B0
db 055h,055h,055h,055h,056h,0AAh,0A8h,044h,02Ah,0A1h,099h,011h,057h,0F5h,045h,06Bh ;C4C0
db 0FCh,00Ah,0AAh,0A0h,050h,0A9h,055h,05Fh,0D7h,0F5h,0FEh,0AAh,0AAh,000h,0AAh,084h ;C4D0
db 064h,020h,05Dh,07Dh,012h,0AAh,0A8h,00Fh,0FFh,0C6h,065h,03Fh,0FFh,0FFh,0FFh,0FFh ;C4E0
db 0FEh,0AAh,0AAh,0AAh,0AAh,010h,008h,010h,080h,015h,024h,0A8h,0A8h,00Ah,0A8h,019h ;C4F0
db 09Dh,042h,0AAh,057h,05Ah,0EAh,0BAh,0AAh,0AAh,082h,0A8h,060h,060h,020h,000h,011h ;C500
db 009h,020h,088h,00Ah,0A1h,099h,099h,094h,0AAh,0AFh,0EBh,0FAh,0FEh,0AAh,0A0h,082h ;C510
db 022h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,080h,008h,00Ah,08Ah,0AAh,0AAh,0AAh,02Ah,0BAh ;C520
db 0BEh,0AFh,0ABh,0AAh                                                             ;C530

dc534    label     byte                     ; picture of factory for of scene 12 and more

db 055h,055h,055h,055h,055h,055h,055h,055h,055h,000h,000h,055h                     ;C534
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C540
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C550
db 055h,055h,055h,055h,040h,055h,055h,001h,055h,055h,055h,055h,055h,055h,055h,055h ;C560
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C570
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,050h,015h,055h,055h,054h ;C580
db 005h,055h,055h,055h,055h,055h,045h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C590
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C5A0
db 055h,055h,055h,005h,055h,055h,055h,055h,050h,07Fh,0FFh,0FFh,0FFh,0D5h,031h,055h ;C5B0
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C5C0
db 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,054h,055h,055h,055h,054h,055h ;C5D0
db 055h,015h,055h,055h,05Fh,0D4h,00Ch,055h,055h,055h,055h,055h,055h,055h,055h,055h ;C5E0
db 055h,055h,05Fh,0F5h,055h,057h,0FDh,055h,055h,0FDh,055h,055h,055h,055h,055h,055h ;C5F0
db 055h,055h,051h,055h,055h,055h,057h,0D5h,055h,045h,055h,055h,05Fh,0FCh,00Ch,055h ;C600
db 055h,055h,055h,050h,005h,055h,055h,055h,055h,055h,0FFh,0FFh,055h,07Fh,0FFh,0D5h ;C610
db 05Fh,0FFh,0D5h,055h,055h,055h,055h,055h,055h,055h,045h,055h,055h,055h,07Fh,0FDh ;C620
db 055h,0D1h,055h,055h,055h,054h,00Ch,055h,055h,055h,055h,005h,050h,055h,055h,055h ;C630
db 055h,055h,0FFh,0FFh,055h,07Fh,0FFh,0D5h,05Fh,0FFh,0D5h,055h,055h,055h,055h,055h ;C640
db 055h,055h,015h,051h,055h,054h,054h,03Dh,057h,064h,055h,055h,045h,054h,00Ch,0FFh ;C650
db 0FFh,0FFh,0F0h,067h,055h,00Fh,0FFh,0FFh,0FFh,0FFh,0FFh,0D7h,0FFh,0FFh,0F5h,0FFh ;C660
db 0FFh,0F5h,0F5h,055h,055h,050h,000h,01Dh,055h,054h,055h,051h,055h,054h,024h,017h ;C670
db 042h,065h,015h,055h,045h,052h,0AAh,015h,05Bh,0FBh,005h,076h,07Dh,050h,055h,055h ;C680
db 055h,057h,0FFh,0DFh,0EFh,0FFh,0F7h,0FAh,07Fh,0F7h,0F5h,055h,055h,044h,044h,04Fh ;C690
db 055h,051h,055h,001h,055h,05Ch,01Ch,015h,0C1h,099h,045h,054h,045h,054h,00Ch,055h ;C6A0
db 07Eh,0A0h,056h,003h,0FFh,055h,005h,055h,055h,055h,0FFh,07Eh,0BEh,0FFh,0DFh,0FBh ;C6B0
db 0FFh,0DFh,0D5h,055h,055h,041h,011h,00Fh,0F5h,045h,005h,002h,076h,074h,024h,026h ;C6C0
db 042h,064h,012h,054h,045h,012h,0AAh,015h,0AAh,085h,066h,000h,04Fh,065h,051h,055h ;C6D0
db 055h,055h,0FFh,0FEh,0AAh,0BFh,0FFh,0EFh,0BFh,0FFh,0D5h,055h,055h,0A0h,000h,02Bh ;C6E0
db 0AEh,045h,045h,001h,098h,018h,018h,019h,081h,098h,012h,0A4h,045h,014h,00Ch,06Ah ;C6F0
db 0AAh,019h,099h,000h,089h,099h,054h,055h,055h,055h,0AFh,0EAh,0AAh,0ABh,0FBh,0AAh ;C700
db 0FAh,0FDh,055h,055h,056h,0AAh,08Ah,0AAh,0AAh,025h,045h,002h,062h,064h,064h,024h ;C710
db 000h,004h,024h,0A8h,045h,012h,0AAh,02Ah,0A8h,060h,066h,000h,040h,066h,055h,015h ;C720
db 055h,06Ah,0FFh,0FEh,0AAh,0BFh,0FFh,0AAh,0AFh,0FFh,0D5h,055h,06Ah,0AAh,002h,0AAh ;C730
db 0AAh,029h,000h,001h,000h,000h,018h,010h,019h,000h,018h,0A8h,084h,014h,00Ch,0AAh ;C740
db 0A1h,090h,099h,001h,000h,001h,099h,045h,05Ah,0ABh,0AAh,0ABh,0AAh,0EAh,0AAh,0EAh ;C750
db 0BAh,0AAh,0B5h,055h,08Ah,0AAh,022h,0A2h,0A8h,0A0h,000h,002h,042h,064h,024h,000h ;C760
db 006h,000h,004h,028h,088h,012h,0AAh,02Ah,086h,060h,026h,002h,000h,000h,000h,012h ;C770
db 0AAh,0AEh,0AAh,0AAh,0EBh,0AAh,0AAh,0BAh,0EAh,0AAh,0AEh,05Ah,088h,08Ah,002h,080h ;C780
db 028h,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,028h,008h,028h,00Ch,0AAh ;C790
db 08Ah,0AAh,0AAh,0AAh,0AAh,0AAh,0AAh,0A2h,0AAh,0BAh,0AAh,0AAh,0BEh,0AAh,0AAh,0AFh ;C7A0
db 0AAh,0AAh,0ABh,0AAh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;C7B0
db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h ;C7C0
.LIST

DataEnd  label     byte                     ; end of data of segment

Data     ENDS

; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°
;
;                              Stack
;
; °°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°°

Zasob    SEGMENT   PARA

         db        1000h dup(?)             ; stack

Zasob    ENDS

         END       Start
