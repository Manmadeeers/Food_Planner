CREATE EXTENSION IF NOT EXISTS pgcrypto;


create or replace function user_register(
    p_username text,
    p_password text
)
returns jsonb
LANGUAGE plpgsql
security DEFINER
as $$
declare
    new_id bigint
begin
    if exists(select 1 from users where username = p_username) THEN
        return jsonb_build_object('success',false,'error','Username already exists');
    end if;

    insert into users (username, password_hash,role)
    values (p_username, crypt(p_password,gen_salt('bf')),'user')
    returning id into new_id;

    return jsonb_build_object(
        'success',true,
        'user',jsonb_build_object(
            'id',new_id,
            'username',p_username,
            'role','user'
        )
    )
exception when others then 
    return jsonb_build_object('success', false, 'error', 'Registration failed: ' || SQLERRM);
end;
$$;

-- create or replace function user_login(
--     p_username text,
--     p_password text
-- )
-- returns jsonb
-- language plpgsql
-- security DEFINER
-- as $$
-- declare
--     stored_hash text;
--     user_id bigint;
--     user_role text;
-- begin
--     select id, password_hash, role
--     into user_id, stored_hash, user_role
--     from users
--     where username=p_username

--     if not found then
--         return jsonb_build_object('success', false, 'error', 'Invalid username or password');
--     end if;

--     IF crypt(p_password, stored_hash) <> stored_hash THEN
--         RETURN jsonb_build_object('success', false, 'error', 'Invalid username or password');
--     END IF;

--     RETURN jsonb_build_object(
--         'success', true,
--         'message', 'Login successful',
--         'user', jsonb_build_object(
--             'id', user_id,
--             'username', p_username,
--             'role', user_role
--         )
--     );
-- EXCEPTION WHEN OTHERS THEN
--     RETURN jsonb_build_object('success', false, 'error', 'Login failed: ' || SQLERRM);
-- END;
-- $$;


-- create or replace function get_profile(
--     p_user_id bigint
-- )
-- returns jsonb
-- language plpgsql
-- security definer
-- as $$
-- begin
--     return(
--         select jsonb_build_object(
--             'success',true,
--             'data',jsonb_build_object(
--                 'id', u.id,
--                 'username',u.username,
--                 'daily_cal_limit',u.daily_cal_limit,
--                 'user_weight',u.user_weight
--             )
--         )
--         from users u
--         where u.id = p_user_id
--     );
-- exception when others then
--     return jsonb_build_object('success', false, 'error', 'Failed to get user info: ' || SQLERRM)
-- end;
-- $$;


-- create or replace function update_weight(
--     p_user_id bigint,
--     p_new_weight numeric(5,2)
-- )
-- returns jsonb
-- language plpgsql
-- security definer
-- as $$
-- begin
--     update users
--     set user_weight = p_new_weight,
--     where id=p_user_id;

--     return jsonb_build_object('success', true, 'message', 'Weight updated');
-- exception when others then
--     return jsonb_build_object('success', false, 'error', 'Failed to update user data: ' || SQLERRM);
-- end;
-- $$;

-- create or replace function update_cal_limit(
--     p_user_id bigint,
--     p_new_limit int
-- )
-- returns jsonb
-- language plpgsql
-- security definer
-- as $$
-- begin
--     update users
--     set daily_cal_limit = p_new_limit,
--     where id=p_user_id;

--     return jsonb_build_object('success', true, 'message', 'Calory limit updated');
-- exception when others then
--     return jsonb_build_object('success', false, 'error', 'Failed to update user data: ' || SQLERRM);
-- end;
-- $$;

-- create or replace function get_weight_history(
--     p_user_id bigint
-- )
-- returns jsonb
-- language plpgsql
-- security definer
-- as $$
-- begin
--     return jsonb_build_object(
--         'success',true,
--         'data',(
--             select jsonb_agg(
--                 jsonb_build_object(
--                     'date',record_date,
--                     'weight',user_weight
--                 )
--             )
--             from weight_history
--             where id=p_user_id
--             order by record_date
--         )
--     );
-- exception when others then
--     return jsonb_build_object('success', false, 'error', 'Failed to get weight history: ' || SQLERRM);
-- end;
-- $$;

-- create or replace function add_weight_record(
--     p_user_id bigint,
--     p_date date,
--     p_weight numeric
-- )
-- returns jsonb
-- language plpgsql
-- security definer
-- as $$
-- begin
--     insert into weight_history(user_id,record_date,weight)
--     values(p_user_id,p_date,p_weight)
--     on conflict (user_id, record_date)
--     do update set weight=EXCLUDED.weight;

--     return jsonb_build_object('success', true, 'message', 'Weight record saved');
-- exception when others then
--     return jsonb_build_object('success', false, 'error', 'Failed to add weight record: ' || SQLERRM);
-- end;
-- $$;



-- create or replace function get_all_users()
-- returns jsonb
-- language plpgsql
-- security definer 
-- as $$
-- begin
--     return jsonb_build_object(
--         'success',true,
--         'data',(
--             select jsonb_agg(
--                 jsonb_build_object(
--                     'id',id,
--                     'username',username,
--                     'role',role,
--                     'daily_cal_limit',daily_cal_limit,
--                     'created_at',created_at
--                 )
--             )
--             from users
--         )
--     );
-- exception when OTHERS then
--     return jsonb_build_object('success',false,'error','Failed to fetch users: ' || SQLERRM);
-- end;
-- $$;

-- create or replace function create_user(
--     p_role text,
--     p_username text,
--     p_password text,
--     p_daily_cal_limit int
-- )
-- return jsonb
-- language plpgsql
-- security definer 
-- as $$
-- declare
--     new_id int;
-- begin
--     insert into users (username, password_hash, daily_cal_limit,role)
--     values (p_username,crypt(p_password,gen_salt('bf')),p_daily_cal_limit,p_role)
--     returning id into new_id;

--     return jsonb_build_object(
--         'success',true,
--         'newID', new_id,
--         'message','User created'
--     );
-- exception
--     when unique_violation then 
--         RETURN jsonb_build_object('success', false, 'error', 'Username already exists');
--     when others then 
--         RETURN jsonb_build_object('success', false, 'error', 'Failed to create administrator: ' || SQLERRM);
-- end;
-- $$;

-- create or replace function delete_user(
--     p_user_id int
-- )
-- returns jsonb
-- language plpgsql
-- security definer
-- as $$
-- begin
--     if not exists(
--         select 1 from users
--         where id=p_user_id
--     ) then
--         return jsonb_build_object('success', false, 'error', 'User not found');
--     end if;


--     delete from users where id=p_user_id;

--     return jsonb_build_object('success', true, 'message', 'User deleted');

-- exception when others then 
--     RETURN jsonb_build_object('success', false, 'error', 'Failed to delete administrator: ' || SQLERRM);
-- end;
-- $$;

