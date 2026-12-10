-- Removes the Tugboat demo crew and everything they made (Harbors, Voyages, Vessels, stars, follows).
delete from auth.users where email like '%@tugboat-demo.invalid';
