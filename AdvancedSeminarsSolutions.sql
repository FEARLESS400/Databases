-- Advanced Seminars MySQL Project
-- Name: Youssef Bouhanch

CREATE DATABASE AdvancedSeminarsSolutions;
USE AdvancedSeminarsSolutions;

CREATE TABLE animateurs(
	id INT PRIMARY KEY AUTO_INCREMENT,
    nomAnim VARCHAR(50),
    prenomAnim VARCHAR(50),
    telAnim int,
    specialite VARCHAR(50),
    email VARCHAR(100)
);

/*
INSERT INTO animateurs(nomAnim, prenomAnim, telAnim, specialite, email)
VALUES ('Bouhnach', 'Ali', '0700112233', 'infra', 'ali@gmail.com');
*/


CREATE TABLE seminaires(
	id INT PRIMARY KEY AUTO_INCREMENT,
    theme VARCHAR(50),
    dateDebut DATE,
    dateFin DATE,
    descrip VARCHAR(50),
    cout_journalier int,
    
    anim_id int,
    FOREIGN KEY (anim_id) REFERENCES animateurs(id)
);

CREATE TABLE activites(
	id INT PRIMARY KEY AUTO_INCREMENT,
    nomActivite VARCHAR(50),
    descripActivite VARCHAR(50),

    seminaire_id int,
    FOREIGN KEY (seminaire_id) REFERENCES seminaires(id)
);

CREATE TABLE membres(
	id INT PRIMARY KEY AUTO_INCREMENT,
    nomMembre VARCHAR(50),
    prenomMomber VARCHAR(50),
    sexeMembre INT,
    telMombre int,
    emailMombre VARCHAR(150)
);
/*
ALTER TABLE membres
MODIFY sexeMembre VARCHAR(50);
select * from membres;
INSERT INTO membres (nomMembre, prenomMomber, sexeMembre, telMombre, emailMombre)
VALUES ('Bouhnach', 'Faty', 'female', '0600000000', '');
delete from membres
where id > 1;
*/

CREATE TABLE reservations(
	id INT PRIMARY KEY AUTO_INCREMENT,
    dateReservation DATE NOT NULL,
    statusReservation VARCHAR(50) NOT NULL,
    
    seminaire_id INT NOT NULL,
	membre_id INT NOT NULL,
    
    UNIQUE (seminaire_id, membre_id),
    
    CONSTRAINT fk_reservations_seminaires FOREIGN KEY (seminaire_id) REFERENCES seminaires(id) ON DELETE CASCADE,
	CONSTRAINT fk_reservations_membres FOREIGN KEY (membre_id) REFERENCES membres(id) ON DELETE CASCADE
	
);
/*
DROP TABLE IF EXISTS reservations;

INSERT INTO reservations (dateReservation, statusReservation, seminaire_id, membre_id)
VALUES (CURDATE(), 'En attente', 1, 1);

*/



-- exercice 1
DELIMITER $$
CREATE PROCEDURE nouveau_seminaire(
	IN p_theme VARCHAR(50),
	IN p_dateDebut DATE,
	IN p_dateFin DATE,
	IN p_descrip VARCHAR(50),
	IN p_cout_journalier int,
	IN p_anim_id int
)
BEGIN  
	DECLARE c INT;
	SELECT COUNT(*) INTO c 
	FROM animateurs WHERE id = p_anim_id;
	IF c != 0 THEN
		INSERT INTO seminaires (theme, dateDebut, dateFin, descrip, cout_journalier, anim_id)
		VALUES (p_theme, p_dateDebut, p_dateFin, p_descrip, p_cout_journalier, p_anim_id);

	ELSE
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Not found';
	END IF;
END $$
CALL nouveau_seminaire(
	'react',
    '2023-09-09',
    '2024-09-09',
    'front end',
    350,
    1
);
/*
SELECT * FROM seminaires;
*/



-- exercice 2
DELIMITER $$
CREATE FUNCTION cout_total(f_prenomAnim VARCHAR(50), f_nomAnim VARCHAR(50))
RETURNS FLOAT
DETERMINISTIC
BEGIN 
	DECLARE total FLOAT;
    
	SELECT 
		IFNULL(SUM(s.cout_journalier), 0) INTO total
		FROM seminaires s
        JOIN animateurs a ON s.anim_id = a.id
        WHERE f_nomAnim = a.nomAnim 
        AND f_prenomAnim = a.prenomAnim;

    RETURN total;
END $$ 
SELECT cout_total('Youssef', 'Bouhnach') AS 'Youssef Bouhnach';
DROP FUNCTION cout_total;



-- exercice 3
DELIMITER $$
CREATE TRIGGER interdit_reservation
BEFORE INSERT 
ON reservations
FOR EACH ROW
BEGIN
	IF NEW.dateReservation > '2025-06-30' AND NEW.dateReservation < '2025-08-01'
    THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'les reservation son interdit au mois juillet';
	END IF;
END;




-- exercice 4
DELIMITER $$
CREATE PROCEDURE creer_reservation(
	IN p_seminaire_id INT,
	IN p_membre_id INT 
)
BEGIN 
	DECLARE num_seminaire INT;
	DECLARE num_membres INT;
    
    SELECT IFNULL(COUNT(*), 0) INTO num_seminaire
    FROM seminaires 
    WHERE id = p_seminaire_id;
    
    IF num_seminaire = 0
    THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'seminaire n''éxist pas';
	END IF;
    
    
    SELECT IFNULL(COUNT(*), 0) INTO num_membres
    FROM membres
    WHERE id = p_membre_id;
    
    IF num_membres = 0
    THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'membre n''éxist pas';
	END IF;
    
    
    INSERT INTO reservations (dateReservation, statusReservation, seminaire_id, membre_id)
    VALUES (CURDATE(), 'En attente', p_seminaire_id, p_membre_id);
    
END $$
 /*
DROP PROCEDURE IF EXISTS creer_reservation;
CALL creer_reservation(1, 1);
select * FROM reservations;

describe reservations;
*/



-- exercice 5
DELIMITER $$
CREATE PROCEDURE confirmer_reservation(
	IN p_reservation_id INT
)
BEGIN

	IF EXISTS (SELECT 1 FROM reservations WHERE id = p_reservation_id)
    THEN 
		UPDATE reservations
		SET statusReservation = 'confirmée'
        WHERE id = p_reservation_id; 
	END IF;
END $$

CALL confirmer_reservation(1);
DROP PROCEDURE IF EXISTS confirmer_reservation;



-- exercice 6
-- add motif column 
ALTER TABLE reservations 
ADD motif VARCHAR(200);

DELIMITER $$
CREATE PROCEDURE annuler_reservation(
	IN p_reservation_id INT,
    IN p_motif VARCHAR(250) 
)
BEGIN 
	IF EXISTS(
		SELECT 1 FROM reservations WHERE id = p_reservation_id
	)
    THEN 
		UPDATE reservations 
        SET statusReservation = 'annulée', 
        motif = p_motif
        WHERE id = p_reservation_id ;
	END IF;
END $$

CALL annuler_reservation (1, 'i don''t want to reserve any more !');
DROP PROCEDURE IF EXISTS annuler_reservation ;
select * from reservations;



-- exercice 7
DELIMITER $$
CREATE PROCEDURE creer_seminaire_complet(
	IN p_theme VARCHAR(50),
    IN p_dateDebut DATE,
    IN p_dateFin DATE,
    IN p_descrip VARCHAR(50),
    IN p_cout_journalier INT,
    IN p_anim_id INT,
    
    IN p_act1 VARCHAR(50),
    IN p_desc1 VARCHAR(150),
    
    IN p_act2 VARCHAR(50),
    IN p_desc2 VARCHAR(150),
    
    IN p_act3 VARCHAR(50),
    IN p_desc3 VARCHAR(150)
)
BEGIN 
	DECLARE last_seminair_id INT;
	
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN 
		ROLLBACK;
	END;
    
	START TRANSACTION;
    
	IF EXISTS(SELECT 1 FROM animateurs WHERE id = p_anim_id)
    THEN
		INSERT INTO seminaires (theme, dateDebut, dateFin, descrip, cout_journalier, anim_id)
		VALUES (p_theme, p_dateDebut, p_dateFin, p_descrip, p_cout_journalier, p_anim_id);
        
        SET last_seminair_id = LAST_INSERT_ID();
        
        INSERT INTO activites(nomActivite, descripActivite, seminaire_id)
        VALUES
			('Activités Technologiques', 'Expériences en réalité virtuelle', last_seminair_id),
            ('Challenges Sportifs', 'tournois multisports', last_seminair_id),
            ('Ateliers Créatifs', 'Street art', last_seminair_id);
				
	END IF;
    
    COMMIT;
END $$
	
CALL creer_seminaire_complet(
	'node',
    '2025-09-09',
    '2026-09-09',
    'backend',
    400,
    2,
    'Activités Technologiques',
    'Expériences en réalité virtuelle',
    'Challenges Sportifs',
    'tournois multisports',
    'Ateliers Créatifs', 
    'Street art'
);
DROP PROCEDURE IF EXISTS creer_seminaire_complet;
select * from seminaires;





-- exercice 8
DELIMITER $$
CREATE TRIGGER before_insert_membres
BEFORE INSERT ON membres
FOR EACH ROW 
BEGIN 
	IF NEW.emailMombre = '' OR NEW.emailMombre IS NULL
    THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'email invalid!';
	END IF;
    
    IF NEW.emailMombre NOT LIKE '%@%'
    THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'email doit contenir @';
	END IF;
END;
$$




-- exercice 9 
DELIMITER $$
CREATE TRIGGER before_insert_seminaires
BEFORE INSERT ON seminaires
FOR EACH ROW 
BEGIN
	IF(NEW.dateDebut > NEW.dateFin)
    THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'invalid date';
    END IF;

END $$


INSERT INTO seminaires (theme, dateDebut, dateFin, descrip, cout_journalier, anim_id)
VALUES ('test', '1999-01-01', '2000-01-01', 'trigger test', '111', 2);

select * from seminaires;



-- exercice 10
DELIMITER $$
CREATE TRIGGER before_insert_reservations
BEFORE INSERT ON reservations
FOR EACH ROW
BEGIN 
	IF NEW.statusReservation NOT LIKE 'en attente' 
		OR NEW.statusReservation NOT LIKE 'confirmée' 
		OR NEW.statusReservation NOT LIKE 'annulée'
	THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'refuser par ce que status reservation n''est pas dans une liste autorisée ex: (''en attente'',''confirmée'',''annulée'') ';
	END IF;
END $$
drop trigger before_insert_reservations;
INSERT INTO reservations (dateReservation, statusReservation, seminaire_id, membre_id)
VALUES (CURDATE(), 'attente', 2, 1);



-- exercice 11 AND exercice 12

-- creation de l'utilisateur: lecture seule.
CREATE USER 'lecture'@'localhost'
IDENTIFIED BY 'lecture123';

GRANT SELECT ON AdvancedSeminarsSolutions.animateurs TO 'lecture';
GRANT SELECT ON AdvancedSeminarsSolutions.seminaires TO 'lecture';
GRANT SELECT ON AdvancedSeminarsSolutions.activites TO 'lecture';
GRANT SELECT ON AdvancedSeminarsSolutions.membres TO 'lecture';
GRANT SELECT ON AdvancedSeminarsSolutions.reservations TO 'lecture';



-- creation d'utilisateur agent_reservation: qui peut gérer uniquement les réservations.
CREATE USER 'agent_reservation'@'localhost'
IDENTIFIED BY 'agent_reservation123';

GRANT SELECT ON AdvancedSeminarsSolutions.seminaires TO 'agent_reservation'@'localhost';
GRANT SELECT ON AdvancedSeminarsSolutions.membres TO 'agent_reservation'@'localhost';
GRANT INSERT, UPDATE ON AdvancedSeminarsSolutions.reservations TO 'agent_reservation'@'localhost';

REVOKE UPDATE ON AdvancedSeminarsSolutions.reservations FROM 'agent_reservation'@'localhost';

GRANT EXECUTE ON AdvancedSeminarsSolutions.creer_reservation TO 'agent_reservation'@'localhost';
GRANT EXECUTE ON AdvancedSeminarsSolutions.confirmer_reservation TO 'agent_reservation'@'localhost';



-- creation d'utilisateur responsable_seminaire : qui peut gérer séminaires + activités.
CREATE USER 'responsable_seminaire'@'localhost'
IDENTIFIED BY 'responsable_seminaire123';

GRANT SELECT, INSERT, UPDATE ON AdvancedSeminarsSolutions.seminaires TO 'responsable_seminaire'@'localhost';
GRANT SELECT, INSERT, UPDATE ON AdvancedSeminarsSolutions.activites TO 'responsable_seminaire'@'localhost';
GRANT SELECT ON AdvancedSeminarsSolutions.animateurs TO 'responsable_seminaire'@'localhost'; 



-- creaction d’utilisateur admin_app : droits larges sauf DROP.
CREATE USER 'admin_app'@'localhost'
IDENTIFIED BY 'admin_app123';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER
ON gestion_seminaires.*
TO 'admin_app'@'localhost';



-- vérifier priviléges
SHOW GRANT FOR 'responsable_seminaire'@'localhost';





