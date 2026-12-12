with Ada.Text_IO;
with PragmARC.Splitting.Strings;

procedure AoA_11_1 is
   type Machine_Word is range -(2 ** 63) .. 2 ** 63 - 1;

   type Instr_Info (Has_Cond : Boolean := False) is record
      Plus    : Boolean; -- True if this is "acc +"; False otherwise
      Operand : Machine_Word;

      case Has_Cond is
      when False =>
         null;
      when True =>
         Less : Boolean; -- True if this is "acc <"; False otherwise
         Comp : Machine_Word;
      end case;
   end record;

   function Cond_Met (Instr : in Instr_Info; Acc : in Machine_Word) return Boolean is
      (if Instr.Less then Acc < Instr.Comp else Acc > Instr.Comp);

   Input : Ada.Text_IO.File_Type;
   Instr : Instr_Info;
   Acc   : Machine_Word := 2026;
begin -- AoA_11_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_11");

   All_Instrs : loop
      exit All_Instrs when Ada.Text_IO.End_Of_File (Input);

      One_Instr : declare
         Line  : constant String                                := Ada.Text_IO.Get_Line (Input);
         Field : constant PragmARC.Splitting.Strings.Field_List := PragmARC.Splitting.Strings.Parsed (Line);
      begin -- One_Instr
         --  Ada.Text_IO.Put_Line (Line & Field.Last_Index'Image);
         --  for I in 1..Field.Last_Index loop Ada.Text_IO.Put(Field.Element(I));end loop;Ada.Text_IO.New_Line;Ada.Text_IO.Skip_Line;
         if Field.Element (4) = "+" then
            if Field.Last_Index < 6 then
               Instr := (Has_Cond => False, Plus => True, Operand => Machine_Word'Value (Field.Element (5) ) );
            else
               Instr := (Has_Cond => True,
                         Plus     => True,
                         Operand  => Machine_Word'Value (Field.Element (5) ),
                         Less     => Field.Element (8) = "<",
                         Comp     => Machine_Word'Value (Field.Element (9) ) );
            end if;
         else
            if Field.Last_Index < 6 then
               Instr := (Has_Cond => False, Plus => False, Operand => Machine_Word'Value (Field.Element (3) ) );
            else
               Instr := (Has_Cond => True,
                         Plus     => False,
                         Operand  => Machine_Word'Value (Field.Element (3) ),
                         Less     => Field.Element (8) = "<",
                         Comp     => Machine_Word'Value (Field.Element (9) ) );
            end if;
         end if;

         if not Instr.Has_Cond or else Cond_Met (Instr, Acc) then
            if Instr.Plus then
               Acc := Acc + Instr.Operand;
            else
               Acc := Instr.Operand - Acc;
            end if;
         end if;
      end One_Instr;
   end loop All_Instrs;

   Ada.Text_IO.Close (File => Input);
   Ada.Text_IO.Put_Line (Item => Acc'Image);
end AoA_11_1;
