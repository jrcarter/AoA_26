with Ada.Text_IO;

procedure AoA_04_1 is
   function Valid_Length (Barcode : in String; Length : in Positive) return Boolean with Pre => Barcode'First = 1;
   -- Returns True if a reconstructed barcode of length Length will match Barcode; False otherwise

   function Valid_Length (Barcode : in String; Length : in Positive) return Boolean is
      Solution : String (1 .. Length) := (others => '?');
      J        : Positive;
   begin -- Valid_Length
      All_Positions : for I in Solution'Range loop
         J := I;

         All_Matches : loop
            exit All_Matches when J not in Barcode'Range;

            if Barcode (J) = '?' then -- Anything will match
               null;
            elsif Solution (I) = '?' then -- Not yet determined
               Solution (I) := Barcode (J);
            elsif Solution (I) /= Barcode (J) then -- Not a match
               return False;
            else -- Matches so far
               null;
            end if;

            J := J + Length;
         end loop All_Matches;
      end loop All_Positions;

      return True;
   end Valid_Length;

   Input : Ada.Text_IO.File_Type;
   Total : Natural := 0;
begin -- AoA_04_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_04");

   All_Barcodes : loop
      exit All_Barcodes when Ada.Text_IO.End_Of_File (Input);

      One_Barcode : declare
         Barcode : constant String := Ada.Text_IO.Get_Line (Input);
      begin -- One_Barcode
         All_Lengths : for L in Barcode'Range loop
            if Valid_Length (Barcode, L) then
               Total := Total + L;

               exit All_Lengths;
            end if;
         end loop All_Lengths;
      end One_Barcode;
   end loop All_Barcodes;

   Ada.Text_IO.Close (File => Input);
   Ada.Text_IO.Put_Line (Item => Total'Image);
end AoA_04_1;
