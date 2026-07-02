--1
with customer_info as (
    select
    customer.id as customer_id,
    customer.name as customer_name,
    count(orders.id) as total_orders
    from customer
    left join orders on customer.id = orders.customer_id
    group by customer.id
)

select
    json_agg(
        json_build_object(
            'customer_id', customer_info.customer_id,
            'name', customer_info.customer_name,
            'total_orders', customer_info.total_orders
        )
    ) as customer_info
from customer_info;

--2
select
    customer.*
from customer
left join orders on customer.id = orders.customer_id
where orders.id isnull;

--3
with customer_amount as (
    select
        customer.name as customer,
        sum(orders.total_amount) as total
    from customer
    join orders on customer.id = orders.customer_id
    group by customer.id
)

select
    json_agg(
        json_build_object(
            'customer', customer_amount.customer,
            'total', customer_amount.total
        )
    )
from customer_amount;

--4
with customer_orders_info as (
    select
        customer.name as customer,
        json_agg(
             json_build_object(
            'id', orders.id,
            'status', orders.status,
            'amount', orders.total_amount
            )
        )
        as order_info
    from orders
    join customer on orders.customer_id = customer.id
    group by customer.id
)

select
    json_agg(
        json_build_object(
            'customer', customer_orders_info.customer,
            'orders', customer_orders_info.order_info
        )
    )
from customer_orders_info;

--5
with order_item_temp as (
    select
        orders.id as order_id,
        json_agg(
            json_build_object(
                'product', order_item.product_name,
                'qty', order_item.quantity,
                'price', order_item.price
            )
        ) as order_item_agg
    from order_item
    join orders on order_item.order_id = orders.id
    group by orders.id
)

select
    json_build_object(
        'orders_id', order_item_temp.order_id,
        'items', order_item_temp.order_item_agg
    )
from order_item_temp;

--6
with cutomer_order_temp as (
    select
        customer.name as customer,
        count(orders.id) as orders,
        sum(orders.total_amount) as revenue
    from customer
    join orders on customer.id = orders.customer_id
    group by customer.id
)

select
    json_agg(
        json_build_object(
            'customer', cutomer_order_temp.customer,
            'orders', cutomer_order_temp.orders,
            'revenue', cutomer_order_temp.revenue
        )
    )
from cutomer_order_temp;

--7
select
    customer.id as id,
    customer.name as name,
    sum(orders.total_amount) as total_amount
from customer
join orders on customer.id = orders.customer_id
group by customer.id
order by sum(orders.total_amount) desc
limit 1;

--8
with customer_order_temp as (select
        customer.id as customer_id,
        customer.name as customer_name,
        count(orders.id) as total_orders,
        sum(orders.total_amount) as total_amount,
        json_agg(
            json_build_object(
                'id', orders.id,
                'amount', orders.total_amount
            )
        ) as order_agg
    from customer
    join orders on customer.id = orders.customer_id
    join order_item on orders.id = order_item.order_id
    group by customer.id
)

select
    json_build_object(
        'customer', json_build_object(
            'id', customer_order_temp.customer_id,
            'name', customer_order_temp.customer_name
        ),
        'statistics', json_build_object(
            'total_orders', customer_order_temp.total_orders,
            'total_amount', customer_order_temp.total_amount
        ),
        'orders', customer_order_temp.order_agg
    )
from customer_order_temp;

--9
select
    customer.id as id,
    customer.name as name,
    sum(order_item.quantity) as total_quantity
from customer
join orders on customer.id = orders.customer_id
join order_item on orders.id = order_item.order_id
group by customer.id