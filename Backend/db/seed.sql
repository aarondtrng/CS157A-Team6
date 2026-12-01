 -- mysql -u <user> -p < Backend/db/seed.sql
USE spartan_finds;


INSERT INTO Category (category_name) VALUES
    ('Backpacks & Bags'),
    ('Electronics'),
    ('Keys'),
    ('ID & Cards'),
    ('Clothing'),
    ('Water Bottles & Drinkware'),
    ('Books & Notebooks'),
    ('Wallets & Money'),
    ('Jewelry & Accessories'),
    ('Other');


-- demo data
-- Test logins (all students, one shared password): 12345678
-- john.doe@sjsu.edu, jane.doe@sjsu.edu, john.smith@sjsu.edu, jane.smith@sjsu.edu, alex.johnson@sjsu.edu
INSERT INTO User (name, email, phone_number, password_hash, profile_description) VALUES
    ('John Doe', 'john.doe@sjsu.edu', '(408) 555-0101',
        'pbkdf2$210000$S5jbGxCb31jyoCwT0KGPIQ==$BQ8iKJ2UMboyFBih1FeoyuRbIm/XjH6jBIXHqb52QSU=',
        'Computer science junior. Usually studying on the 4th floor of MLK.'),
    ('Jane Doe', 'jane.doe@sjsu.edu', '(408) 555-0102',
        'pbkdf2$210000$xVqpI8n7r2PpbuZodjqc/g==$N8EeZ6GoTuIMsfkw9l1iOfsf/0KBE+6CKez8Pff3Sa8=',
        'Kinesiology major, at the SRAC most mornings.'),
    ('John Smith', 'john.smith@sjsu.edu', NULL,
        'pbkdf2$210000$sgJGPGXXykO1v9uAL5eWyQ==$AjirU/bGOuiNlNjK/4t1pca6SlqjOGc8XETe67EgQlI=',
        'Mechanical engineering student.'),
    ('Jane Smith', 'jane.smith@sjsu.edu', '(669) 555-0104',
        'pbkdf2$210000$qlyJwZt7X5/DHiEeVLSpgQ==$RfkwukCvEiD4pXmTkZiXAV2k46sGFBxpr65hcIwZ7UY=',
        NULL),
    ('Alex Johnson', 'alex.johnson@sjsu.edu', NULL,
        'pbkdf2$210000$azE9JAhQvAs3MbhzkThEvw==$GiI4/jy9GbsTXKxzx47wByevxcYNp+/qsIwl9TUt/Ac=',
        'Business major who walks past Clark Hall every day.');


INSERT INTO Item (user_id, category_id, title, description, type) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'),
        (SELECT category_id FROM Category WHERE category_name = 'Backpacks & Bags'),
        'Black JanSport backpack',
        'Lost my black JanSport backpack on the 4th floor of MLK Library. It has a laptop sleeve and a small Spartan keychain on the zipper.',
        'LOST'),
    ((SELECT user_id FROM User WHERE email = 'jane.doe@sjsu.edu'),
        (SELECT category_id FROM Category WHERE category_name = 'Water Bottles & Drinkware'),
        'Silver Hydro Flask with stickers',
        'Found a 32 oz silver Hydro Flask by the water fountains in the SRAC. It is covered in stickers.',
        'FOUND'),
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        (SELECT category_id FROM Category WHERE category_name = 'Keys'),
        'Car keys with blue Spartan lanyard',
        'Found a set of car keys on a blue SJSU lanyard in room 189 of the Engineering Building.',
        'FOUND'),
    ((SELECT user_id FROM User WHERE email = 'jane.smith@sjsu.edu'),
        (SELECT category_id FROM Category WHERE category_name = 'Electronics'),
        'AirPods Pro charging case',
        'Lost my AirPods Pro case somewhere in the Student Union food court around noon. White case, small scratch on the lid.',
        'LOST'),
    ((SELECT user_id FROM User WHERE email = 'alex.johnson@sjsu.edu'),
        (SELECT category_id FROM Category WHERE category_name = 'ID & Cards'),
        'SJSU Tower Card',
        'Found a Tower Card on a bench outside Clark Hall.',
        'FOUND');


INSERT INTO Location (item_id, longitude, latitude, location_name) VALUES
    ((SELECT item_id FROM Item WHERE title = 'Black JanSport backpack'),
        -121.8850000, 37.3355000, 'MLK Library, 4th floor'),
    ((SELECT item_id FROM Item WHERE title = 'Silver Hydro Flask with stickers'),
        -121.8792000, 37.3347000, 'Spartan Recreation and Aquatic Center'),
    ((SELECT item_id FROM Item WHERE title = 'Car keys with blue Spartan lanyard'),
        -121.8817000, 37.3371000, 'Engineering Building, room 189'),
    ((SELECT item_id FROM Item WHERE title = 'AirPods Pro charging case'),
        -121.8811000, 37.3363000, 'Student Union food court'),
    ((SELECT item_id FROM Item WHERE title = 'SJSU Tower Card'),
        -121.8826000, 37.3360000, 'Outside Clark Hall');


-- Ownership requests on FOUND posts, never on the requester's own post. All start PENDING (the default).
INSERT INTO ItemRequest (requester_id, item_id, request_description) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'Silver Hydro Flask with stickers'),
        'One of the stickers is a small orange cat, and there is a dent near the bottom of the bottle.'),
    ((SELECT user_id FROM User WHERE email = 'jane.smith@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'Car keys with blue Spartan lanyard'),
        'The key ring also has a small silver Honda key fob with a cracked button.'),
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'Car keys with blue Spartan lanyard'),
        'My lanyard has the initials JD written in marker on the back of the clip.'),
    ((SELECT user_id FROM User WHERE email = 'jane.smith@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'SJSU Tower Card'),
        'The card has a student ID ending in 4417 and a photo with a blue background.'),
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'Silver Hydro Flask with stickers'),
        'I think it is mine, it is silver with a black lid.');


-- Each notification goes to the owner of the requested post.
INSERT INTO Notification (user_id, request_id, message, notification_type) VALUES
    ((SELECT user_id FROM User WHERE email = 'jane.doe@sjsu.edu'),
        (SELECT request_id FROM ItemRequest WHERE request_description = 'One of the stickers is a small orange cat, and there is a dent near the bottom of the bottle.'),
        'John Doe requested your post "Silver Hydro Flask with stickers".', 'REQUEST_CREATED'),
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        (SELECT request_id FROM ItemRequest WHERE request_description = 'The key ring also has a small silver Honda key fob with a cracked button.'),
        'Jane Smith requested your post "Car keys with blue Spartan lanyard".', 'REQUEST_CREATED'),
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        (SELECT request_id FROM ItemRequest WHERE request_description = 'My lanyard has the initials JD written in marker on the back of the clip.'),
        'John Doe requested your post "Car keys with blue Spartan lanyard".', 'REQUEST_CREATED'),
    ((SELECT user_id FROM User WHERE email = 'alex.johnson@sjsu.edu'),
        (SELECT request_id FROM ItemRequest WHERE request_description = 'The card has a student ID ending in 4417 and a photo with a blue background.'),
        'Jane Smith requested your post "SJSU Tower Card".', 'REQUEST_CREATED'),
    ((SELECT user_id FROM User WHERE email = 'jane.doe@sjsu.edu'),
        (SELECT request_id FROM ItemRequest WHERE request_description = 'I think it is mine, it is silver with a black lid.'),
        'John Smith requested your post "Silver Hydro Flask with stickers".', 'REQUEST_CREATED');


-- Item reports also store the post owner as reported_user_id, the same way the app saves them.
-- Profile reports leave item_id NULL. All start PENDING (the default).
INSERT INTO Report (reported_by_user_id, item_id, reported_user_id, reason) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'AirPods Pro charging case'),
        (SELECT user_id FROM User WHERE email = 'jane.smith@sjsu.edu'),
        'This post looks like a duplicate of another listing.'),
    ((SELECT user_id FROM User WHERE email = 'jane.smith@sjsu.edu'),
        NULL,
        (SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'),
        'Sent me rude messages about my request.'),
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'Car keys with blue Spartan lanyard'),
        (SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        'The description includes a personal phone number.'),
    ((SELECT user_id FROM User WHERE email = 'jane.doe@sjsu.edu'),
        NULL,
        (SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'),
        'Profile description seemed inappropriate.'),
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'),
        (SELECT item_id FROM Item WHERE title = 'Silver Hydro Flask with stickers'),
        (SELECT user_id FROM User WHERE email = 'jane.doe@sjsu.edu'),
        'Posted in the wrong category.');


-- Conversations. A Conversation row has only an ID and a date, both filled in by default, so each one is
-- added on its own and the rows after it use the newest conversation_id (MAX) to refer to it. Each
-- conversation has exactly two participants, and every message is sent by one of them. Likewise, each
-- message photo uses the newest message_id.

-- Conversation 1: John Doe and Jane Doe
INSERT INTO Conversation () VALUES ();

INSERT INTO ConversationParticipant (user_id, conversation_id)
    SELECT user_id, (SELECT MAX(conversation_id) FROM Conversation)
    FROM User
    WHERE email IN ('john.doe@sjsu.edu', 'jane.doe@sjsu.edu');

INSERT INTO Message (sender_id, conversation_id, text) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        'Hi Jane, I think the Hydro Flask you found is mine. I sent a request with details.'),
    ((SELECT user_id FROM User WHERE email = 'jane.doe@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        'Thanks! I will take a look at your request tonight.');

-- Conversation 2: John Smith and John Doe
INSERT INTO Conversation () VALUES ();

INSERT INTO ConversationParticipant (user_id, conversation_id)
    SELECT user_id, (SELECT MAX(conversation_id) FROM Conversation)
    FROM User
    WHERE email IN ('john.smith@sjsu.edu', 'john.doe@sjsu.edu');

INSERT INTO Message (sender_id, conversation_id, text) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        'Want to meet at the Engineering Building lobby tomorrow at 2 so you can check the keys?');

INSERT INTO MessageAttachment (message_id, image_url) VALUES
    ((SELECT MAX(message_id) FROM Message), 'message-uploads/00000000-0000-4000-8000-000000000001.png');

-- Conversation 3: Jane Smith and Alex Johnson (includes a photo-only message, so its text is NULL)
INSERT INTO Conversation () VALUES ();

INSERT INTO ConversationParticipant (user_id, conversation_id)
    SELECT user_id, (SELECT MAX(conversation_id) FROM Conversation)
    FROM User
    WHERE email IN ('jane.smith@sjsu.edu', 'alex.johnson@sjsu.edu');

INSERT INTO Message (sender_id, conversation_id, text) VALUES
    ((SELECT user_id FROM User WHERE email = 'jane.smith@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        'Here is a photo of my Tower Card from last semester.');

INSERT INTO MessageAttachment (message_id, image_url) VALUES
    ((SELECT MAX(message_id) FROM Message), 'message-uploads/00000000-0000-4000-8000-000000000002.jpg');

INSERT INTO Message (sender_id, conversation_id, text) VALUES
    ((SELECT user_id FROM User WHERE email = 'alex.johnson@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        NULL);

INSERT INTO MessageAttachment (message_id, image_url) VALUES
    ((SELECT MAX(message_id) FROM Message), 'message-uploads/00000000-0000-4000-8000-000000000003.jpg'),
    ((SELECT MAX(message_id) FROM Message), 'message-uploads/00000000-0000-4000-8000-000000000004.jpg');

-- Conversation 4: John Smith and Jane Smith
INSERT INTO Conversation () VALUES ();

INSERT INTO ConversationParticipant (user_id, conversation_id)
    SELECT user_id, (SELECT MAX(conversation_id) FROM Conversation)
    FROM User
    WHERE email IN ('john.smith@sjsu.edu', 'jane.smith@sjsu.edu');

INSERT INTO Message (sender_id, conversation_id, text) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.smith@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        'Do you remember anything else about the key fob?');

-- Conversation 5: John Doe and Jane Smith
INSERT INTO Conversation () VALUES ();

INSERT INTO ConversationParticipant (user_id, conversation_id)
    SELECT user_id, (SELECT MAX(conversation_id) FROM Conversation)
    FROM User
    WHERE email IN ('john.doe@sjsu.edu', 'jane.smith@sjsu.edu');

INSERT INTO Message (sender_id, conversation_id, text) VALUES
    ((SELECT user_id FROM User WHERE email = 'john.doe@sjsu.edu'), (SELECT MAX(conversation_id) FROM Conversation),
        'Saw your AirPods post. I will keep an eye out in the Union.');

INSERT INTO MessageAttachment (message_id, image_url) VALUES
    ((SELECT MAX(message_id) FROM Message), 'message-uploads/00000000-0000-4000-8000-000000000005.png');
