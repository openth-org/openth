--[[ Copyright (c) 2027 Jan Bakalar

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
of the Software, and to permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. --]]

--[[ The baby a mother takes home in a sling: where it is in each of her
animations on the way. Made by a script, like the pictures.

For each animation the runs of steps that look alike: how many steps, the
picture in Bitmap/mother_sling.spec (0: nothing to see) and its top left corner
from the mother's place. As with the bump (maternity_bump.lua), a picture is
only what is seen of it. The same pictures with a dark-skinned baby follow
after the first ones. ]]
return {
  pictures = 20,

  steps = {
    [0] = {{1,1,-5,-21}, {1,1,-6,-22}, {1,1,-5,-22}, {1,1,-4,-21}, {1,1,-4,-22}, {1,1,-5,-21},},
    [2] = {{1,2,-3,-24}, {1,3,-5,-25}, {1,4,-2,-24}, {1,5,-5,-22}, {1,3,-6,-25}, {1,6,-2,-25},},
    [8] = {{1,1,-7,-16},},
    [10] = {{1,3,-6,-23},},
    [258] = {
      {1,1,-13,-19}, {1,7,-22,-14}, {1,1,-22,-11}, {1,1,-21,-11}, {1,1,-16,-12}, {1,1,-13,-15},
      {1,1,-9,-18}, {1,8,-5,-21}, {1,9,-1,-19}, {1,10,5,-21}, {1,11,9,-25}, {1,12,16,-33},
    },
    [260] = {
      {1,13,-23,-36}, {1,14,-28,-39}, {1,0}, {1,15,-37,-40}, {1,16,-32,-35}, {1,3,-28,-35},
      {1,4,-22,-30}, {1,5,-18,-27}, {1,3,-15,-25}, {1,6,-7,-22},
    },
    [2864] = {
      {1,1,-5,-18}, {1,1,0,-19}, {1,1,3,-20}, {1,1,8,-22}, {1,1,10,-22}, {1,1,15,-24}, {1,1,16,-27},
      {1,1,21,-29}, {1,1,26,-32},
    },
    [2866] = {
      {1,17,-31,-31}, {1,18,-30,-33}, {1,19,-24,-30}, {1,20,-14,-25}, {1,2,-8,-23}, {1,3,-7,-22},
    },
  },
}
