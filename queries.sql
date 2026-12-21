
-- Query 1
select bookings.id as booking_id ,
  users.name as attendee_name,
  event_id,
  events.title as event_title,
  tickets_booked,
  total_price,
  status 
  from bookings
  inner join users on attendee_id=users.id 
  inner join events on event_id=events.id
  order by bookings.id
  ;



-- Query 2
select events.id as event_id,
  events.title,
events.category from events 
where not exists (
  select event_id from bookings
  where bookings.event_id=events.id
  
)
  order by events.id;



-- Query 3
select id as event_id,title,available_seats,price from events 
where category='tech' and available_seats>=1 and date >= '2027-02-01 09:00:00+06' 
order by date,id;


-- Query 4
select event_id,events.title as title,count(*) as confirmed_bookings ,sum(tickets_booked) as tickets_sold,sum(total_price) as revenue
  from bookings 
  join events on event_id=events.id 
  where status='confirmed' 
  group by event_id,events.title 
  having count(*)>2 
  order by sum(total_price) desc,event_id;



