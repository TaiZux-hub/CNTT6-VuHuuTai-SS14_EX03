Use RikkeiClinicDb;

delimiter //
create procedure ProcessPrescription( 
	in p_patient_id int, 
    in p_medicine_id int, 
    in p_quantity int, 
    out p_message_text varchar(255)
)
begin 
	declare stock_in_now int;
    declare pr_price decimal(18, 2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    begin
		rollback;
        SET p_message_text = 'Lỗi: Hệ thống xử lý thất bại';
	end;
    start transaction;

	select stock, price 
    into stock_in_now, pr_price
    from Medicines
    where medicine_id = p_medicine_id;	
    
    if stock_in_now < p_quantity then
		rollback;
		SET p_message_text = 'Lỗi: Số lượng tồn kho không đủ';
	else 
		update medicines set stock = stock - p_quantity where medicine_id = p_medicine_id;
		update patient_invoices set total_due = total_due + (p_quantity * pr_price) where patient_id = p_patient_id;
        commit ;
      SET p_message_text = 'Đã cấp phát thành công';
      end if;
end //
delimiter ;

CALL ProcessPrescription(1, 1, 2, @message);
SELECT @message;

CALL ProcessPrescription(1, 1, 100, @message);
SELECT @message;

SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;