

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
