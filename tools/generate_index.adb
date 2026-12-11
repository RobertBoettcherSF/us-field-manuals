-- Regenerate INDEX.md from data/manuals.csv.
-- Build: gnatmake -gnat2022 -o tools/generate_index tools/generate_index.adb
-- Run:  tools/generate_index data/manuals.csv INDEX.md

with Ada.Command_Line;
with Ada.Containers;
with Ada.Containers.Indefinite_Ordered_Maps;
with Ada.Containers.Vectors;
with Ada.Strings.Unbounded;
with Ada.Text_IO;

procedure Generate_Index is
   use Ada.Strings.Unbounded;
   package IO renames Ada.Text_IO;

   type Manual is record
      Number, Title, Status, Edition, Distribution, Listed_Only, Reason,
      Topic, Guide, Sort_Key : Unbounded_String;
   end record;

   package Manual_Vectors is new Ada.Containers.Vectors (Positive, Manual);
   use Manual_Vectors;

   package Count_Maps is new Ada.Containers.Indefinite_Ordered_Maps
     (Key_Type => String, Element_Type => Natural);

   function S (Value : Unbounded_String) return String renames To_String;

   function Img (Value : Natural) return String is
      Raw : constant String := Value'Image;
   begin
      return Raw (Raw'First + 1 .. Raw'Last);
   end Img;

   function Img (Value : Ada.Containers.Count_Type) return String is
      Raw : constant String := Value'Image;
   begin
      return Raw (Raw'First + 1 .. Raw'Last);
   end Img;

   function Order (Topic : String) return Natural is
   begin
      if Topic = "the-army" then return 10;
      elsif Topic = "doctrine-and-terms" then return 20;
      elsif Topic = "leadership" then return 30;
      elsif Topic = "training" then return 40;
      elsif Topic = "physical-readiness" then return 50;
      elsif Topic = "individual-skills" then return 60;
      elsif Topic = "health" then return 70;
      elsif Topic = "personnel-recovery" then return 80;
      elsif Topic = "legal" then return 90;
      elsif Topic = "religious-support" then return 100;
      elsif Topic = "bands" then return 110;
      elsif Topic = "military-history" then return 120;
      elsif Topic = "public-affairs" then return 130;
      elsif Topic = "operations" then return 140;
      elsif Topic = "stability" then return 150;
      elsif Topic = "civil-affairs" then return 160;
      elsif Topic = "civil-support" then return 170;
      elsif Topic = "special-operations" then return 180;
      elsif Topic = "intelligence" then return 190;
      elsif Topic = "targeting" then return 200;
      elsif Topic = "information" then return 210;
      elsif Topic = "fires" then return 220;
      elsif Topic = "weapons" then return 230;
      elsif Topic = "air-defense" then return 240;
      elsif Topic = "aviation" then return 250;
      elsif Topic = "protection" then return 260;
      elsif Topic = "engineer" then return 270;
      elsif Topic = "explosives" then return 280;
      elsif Topic = "cbrn" then return 290;
      elsif Topic = "cyber-and-ew" then return 300;
      elsif Topic = "space" then return 310;
      elsif Topic = "mission-command" then return 320;
      elsif Topic = "signal" then return 330;
      elsif Topic = "planning" then return 340;
      elsif Topic = "sustainment" then return 350;
      elsif Topic = "transportation" then return 360;
      elsif Topic = "military-police" then return 370;
      elsif Topic = "marine-corps" then return 380;
      else return 900;
      end if;
   end Order;

   function Heading (Topic : String) return String is
   begin
      if Topic = "the-army" then return "The Army";
      elsif Topic = "doctrine-and-terms" then return "Doctrine, terms, and symbols";
      elsif Topic = "leadership" then return "Leadership";
      elsif Topic = "training" then return "Training";
      elsif Topic = "physical-readiness" then return "Physical readiness";
      elsif Topic = "individual-skills" then return "Individual skills";
      elsif Topic = "health" then return "Health, first aid, and field sanitation";
      elsif Topic = "personnel-recovery" then return "Personnel recovery";
      elsif Topic = "legal" then return "Law";
      elsif Topic = "religious-support" then return "Religious support";
      elsif Topic = "bands" then return "Bands and ceremonial music";
      elsif Topic = "military-history" then return "Military history";
      elsif Topic = "public-affairs" then return "Public affairs";
      elsif Topic = "operations" then return "Operations and tactics";
      elsif Topic = "stability" then return "Stability and counterinsurgency";
      elsif Topic = "civil-affairs" then return "Civil affairs";
      elsif Topic = "civil-support" then return "Defense support of civil authorities";
      elsif Topic = "special-operations" then return "Special operations";
      elsif Topic = "intelligence" then return "Intelligence";
      elsif Topic = "targeting" then return "Targeting";
      elsif Topic = "information" then return "Information and military deception";
      elsif Topic = "fires" then return "Fires and field artillery";
      elsif Topic = "weapons" then return "Weapons employment and gunnery";
      elsif Topic = "air-defense" then return "Air and missile defense";
      elsif Topic = "aviation" then return "Aviation and airspace";
      elsif Topic = "protection" then return "Protection";
      elsif Topic = "engineer" then return "Engineer operations";
      elsif Topic = "explosives" then return "Explosives, mines, and explosive ordnance";
      elsif Topic = "cbrn" then return "Chemical, biological, radiological, and nuclear";
      elsif Topic = "cyber-and-ew" then return "Cyberspace and electromagnetic warfare";
      elsif Topic = "space" then return "Space";
      elsif Topic = "mission-command" then return "Mission command";
      elsif Topic = "signal" then return "Signal and networks";
      elsif Topic = "planning" then return "Planning";
      elsif Topic = "sustainment" then return "Sustainment";
      elsif Topic = "transportation" then return "Transportation and driver training";
      elsif Topic = "military-police" then return "Military police and detainees";
      elsif Topic = "marine-corps" then return "Marine Corps publications not placed above";
      else return "Other";
      end if;
   end Heading;

   function Cell (Value : Unbounded_String) return String is
      Result : Unbounded_String;
   begin
      declare
         Text : constant String := S (Value);
      begin
         for I in Text'Range loop
            if Text (I) = '|' then
               Append (Result, '/');
            elsif Text (I) = ASCII.LF or else Text (I) = ASCII.CR then
               Append (Result, ' ');
            else
               Append (Result, Text (I));
            end if;
         end loop;
      end;
      return S (Result);
   end Cell;

   function Listed_Cell (Item : Manual) return String is
   begin
      if S (Item.Listed_Only) = "yes" then
         return "yes (" & Cell (Item.Reason) & ")";
      else
         return "no";
      end if;
   end Listed_Cell;

   function Guide_Cell (Value : Unbounded_String) return String is
   begin
      if Length (Value) = 0 then
         return "";
      else
         return "[" & S (Value) & "](" & S (Value) & ")";
      end if;
   end Guide_Cell;

   procedure Take_Field
     (Line : String; Index : in out Natural; Field : out Unbounded_String)
   is
      Buf : Unbounded_String;
   begin
      Field := Null_Unbounded_String;
      if Index > Line'Length then
         return;
      end if;
      if Line (Index) = '"' then
         Index := Index + 1;
         while Index <= Line'Length loop
            if Line (Index) = '"' then
               if Index < Line'Length and then Line (Index + 1) = '"' then
                  Append (Buf, '"');
                  Index := Index + 2;
               else
                  Index := Index + 1;
                  exit;
               end if;
            else
               Append (Buf, Line (Index));
               Index := Index + 1;
            end if;
         end loop;
      else
         while Index <= Line'Length and then Line (Index) /= ',' loop
            Append (Buf, Line (Index));
            Index := Index + 1;
         end loop;
      end if;
      if Index <= Line'Length and then Line (Index) = ',' then
         Index := Index + 1;
      end if;
      Field := Buf;
   end Take_Field;

   function Parse_Line (Line : String) return Manual is
      Fields : array (1 .. 14) of Unbounded_String;
      Index  : Natural := 1;
      Item   : Manual;
   begin
      for N in Fields'Range loop
         Take_Field (Line, Index, Fields (N));
      end loop;
      if Index <= Line'Length then
         raise Constraint_Error with "too many CSV fields";
      end if;
      Item.Number := Fields (3);
      Item.Title := Fields (4);
      Item.Status := Fields (5);
      Item.Edition := Fields (6);
      Item.Distribution := Fields (7);
      Item.Listed_Only := Fields (8);
      Item.Reason := Fields (9);
      Item.Topic := Fields (10);
      Item.Guide := Fields (11);
      Item.Sort_Key := Fields (14);
      return Item;
   end Parse_Line;

   function Before (Left, Right : Manual) return Boolean is
   begin
      if Order (S (Left.Topic)) /= Order (S (Right.Topic)) then
         return Order (S (Left.Topic)) < Order (S (Right.Topic));
      elsif S (Left.Topic) /= S (Right.Topic) then
         return S (Left.Topic) < S (Right.Topic);
      else
         return S (Left.Sort_Key) < S (Right.Sort_Key);
      end if;
   end Before;

   procedure Sort (Items : in out Vector) is
   begin
      for I in Items.First_Index + 1 .. Items.Last_Index loop
         declare
            Key : constant Manual := Items (I);
            J   : Natural := I;
         begin
            while J > Items.First_Index and then Before (Key, Items (J - 1)) loop
               Items.Replace_Element (J, Items (J - 1));
               J := J - 1;
            end loop;
            Items.Replace_Element (J, Key);
         end;
      end loop;
   end Sort;

   Input_Path  : constant String :=
     (if Ada.Command_Line.Argument_Count >= 1
      then Ada.Command_Line.Argument (1) else "data/manuals.csv");
   Output_Path : constant String :=
     (if Ada.Command_Line.Argument_Count >= 2
      then Ada.Command_Line.Argument (2) else "INDEX.md");

   Input  : IO.File_Type;
   Output : IO.File_Type;
   Items  : Vector;
   Reasons : Count_Maps.Map;
   Listed_Yes : Natural := 0;
begin
   IO.Open (Input, IO.In_File, Input_Path);
   while not IO.End_Of_File (Input) loop
      declare
         Line : constant String := IO.Get_Line (Input);
      begin
         if Line'Length >= 7
           and then Line (Line'First .. Line'First + 6) = "service"
         then
            null;
         elsif Line'Length > 0 then
            Items.Append (Parse_Line (Line));
         end if;
      end;
   end loop;
   IO.Close (Input);
   Sort (Items);

   for Item of Items loop
      if S (Item.Listed_Only) = "yes" then
         Listed_Yes := Listed_Yes + 1;
         declare
            Key : constant String := S (Item.Reason);
         begin
            if Reasons.Contains (Key) then
               Reasons.Replace (Key, Reasons.Element (Key) + 1);
            else
               Reasons.Insert (Key, 1);
            end if;
         end;
      end if;
   end loop;

   IO.Create (Output, IO.Out_File, Output_Path);
   IO.Put_Line (Output, "# Field manual catalogue");
   IO.New_Line (Output);
   IO.Put_Line (Output, "Generated from `data/manuals.csv` by `tools/generate_index.adb`.");
   IO.Put_Line (Output, "Regenerate this file after changing the CSV. Do not edit it by hand.");
   IO.New_Line (Output);
   IO.Put_Line (Output, "Each row is a publication we could tie to a source. `unknown` means the source we used did not state that field.");
   IO.Put_Line (Output, "Source URLs and notes, including proponent and supersession, are in the CSV.");
   IO.Put_Line (Output, "A guide link means an original summary in this repository. Listed-only rows have no guide.");
   IO.New_Line (Output);
   IO.Put_Line (Output, "Distribution values: `A` is approved for public release; `C` is US government agencies and their contractors; `US-government-agencies-only` quotes a statement that limited release to US government agencies and did not print a letter code; classification markings are taken from the title when that is all the product map showed; `publicly-releasable` means the Marine Corps publications library described the list that way and did not give a Department of Defense distribution code; `unknown` means no code was found.");
   IO.Put_Line (Output, "Status `unknown` means the edition was read, but the active product map did not list it and no supersession or rescission record was opened.");
   IO.New_Line (Output);
   IO.Put_Line (Output, "## Counts");
   IO.New_Line (Output);
   IO.Put_Line (Output, "- Publications: " & Img (Items.Length));
   IO.Put_Line (Output, "- Listed only, no derived guide: " & Img (Listed_Yes));
   IO.New_Line (Output);
   IO.Put_Line (Output, "| Listed-only reason | Count |");
   IO.Put_Line (Output, "| --- | --- |");
   declare
      use Count_Maps;
      Cursor : Count_Maps.Cursor := Reasons.First;
   begin
      while Has_Element (Cursor) loop
         IO.Put_Line
           (Output,
            "| " & Key (Cursor) & " | " & Img (Element (Cursor)) & " |");
         Next (Cursor);
      end loop;
   end;
   IO.New_Line (Output);
   IO.Put_Line (Output, "## By topic");
   IO.New_Line (Output);

   declare
      Current : Unbounded_String := Null_Unbounded_String;
      In_Table : Boolean := False;
      Topic_Count : Natural := 0;
   begin
      for Item of Items loop
         if S (Item.Topic) /= S (Current) then
            if In_Table then
               IO.New_Line (Output);
               IO.Put_Line (Output, Img (Topic_Count) & " entries.");
               IO.New_Line (Output);
            end if;
            Current := Item.Topic;
            Topic_Count := 0;
            In_Table := True;
            IO.Put_Line (Output, "### " & Heading (S (Item.Topic)));
            IO.New_Line (Output);
            IO.Put_Line (Output, "| Number | Title | Edition | Status | Distribution | Listed only | Guide |");
            IO.Put_Line (Output, "| --- | --- | --- | --- | --- | --- | --- |");
         end if;
         Topic_Count := Topic_Count + 1;
         IO.Put_Line
           (Output,
            "| " & Cell (Item.Number)
            & " | " & Cell (Item.Title)
            & " | " & Cell (Item.Edition)
            & " | " & Cell (Item.Status)
            & " | " & Cell (Item.Distribution)
            & " | " & Listed_Cell (Item)
            & " | " & Guide_Cell (Item.Guide)
            & " |");
      end loop;
      if In_Table then
         IO.New_Line (Output);
         IO.Put_Line (Output, Img (Topic_Count) & " entries.");
         IO.New_Line (Output);
      end if;
   end;

   IO.Close (Output);
   IO.Put_Line ("Wrote" & Items.Length'Image & " publications to " & Output_Path);
end Generate_Index;
