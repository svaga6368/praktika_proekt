from sqlalchemy.orm import Session
from . import models, schemas, auth
from datetime import datetime
from typing import Optional, List

def get_all_users(db: Session):
    return db.query(models.User).all()

def update_user_role(db: Session, user_id: int, new_role: str):
    db_user = db.query(models.User).filter(models.User.id == user_id).first()
    if db_user:
        db_user.role = new_role
        db.commit()
        db.refresh(db_user)
    return db_user

def get_teacher_tests(db: Session, teacher_id: int):
    return db.query(models.Test).filter(models.Test.teacher_id == teacher_id).all()

def get_test_results_for_teacher(db: Session, teacher_id: int):
    # Get all tests by this teacher
    tests = db.query(models.Test.id).filter(models.Test.teacher_id == teacher_id).subquery()
    return db.query(models.TestResult).filter(models.TestResult.test_id.in_(tests)).all()

def get_user_by_email(db: Session, email: str):
    return db.query(models.User).filter(models.User.email == email).first()

def create_user(db: Session, user: schemas.UserCreate):
    hashed_password = auth.get_password_hash(user.password)
    db_user = models.User(
        email=user.email,
        name=user.name,
        password_hash=hashed_password,
        role=user.role,
        group_id=user.group_id
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user

def get_schedule_by_group(db: Session, group_id: int):
    return db.query(models.ScheduleItem).filter(models.ScheduleItem.group_id == group_id).all()

def create_schedule_item(db: Session, item: schemas.ScheduleItemBase):
    db_item = models.ScheduleItem(**item.dict())
    db.add(db_item)
    db.commit()
    db.refresh(db_item)
    return db_item

def get_tests(db: Session):
    return db.query(models.Test).all()

def create_test(db: Session, test: schemas.TestCreate):
    db_test = models.Test(title=test.title, subject=test.subject, teacher_id=test.teacher_id)
    db.add(db_test)
    db.commit()
    db.refresh(db_test)
    
    for q in test.questions:
        db_q = models.Question(**q.dict(), test_id=db_test.id)
        db.add(db_q)
    
    db.commit()
    db.refresh(db_test)
    return db_test

def create_test_result(db: Session, result: schemas.TestResultBase, user_id: int):
    db_result = models.TestResult(**result.dict(), user_id=user_id)
    db.add(db_result)
    db.commit()
    db.refresh(db_result)
    return db_result

def create_mood_log(db: Session, log: schemas.MoodLogBase, user_id: int):
    db_log = models.MoodLog(**log.dict(), user_id=user_id)
    db.add(db_log)
    db.commit()
    db.refresh(db_log)
    return db_log

def get_mood_logs(db: Session, user_id: int):
    return db.query(models.MoodLog).filter(models.MoodLog.user_id == user_id).all()

def create_medical_document(db: Session, doc: schemas.MedicalDocumentBase, user_id: int):
    db_doc = models.MedicalDocument(**doc.dict(), user_id=user_id)
    db.add(db_doc)
    db.commit()
    db.refresh(db_doc)
    return db_doc

def get_medical_documents(db: Session, user_id: Optional[int] = None):
    query = db.query(models.MedicalDocument)
    if user_id:
        query = query.filter(models.MedicalDocument.user_id == user_id)
    return query.all()

def update_medical_document(db: Session, doc_id: int, update: schemas.MedicalDocumentUpdate):
    db_doc = db.query(models.MedicalDocument).filter(models.MedicalDocument.id == doc_id).first()
    if db_doc:
        db_doc.status = update.status
        if update.comment:
            db_doc.comment = update.comment
        db.commit()
        db.refresh(db_doc)
    return db_doc
