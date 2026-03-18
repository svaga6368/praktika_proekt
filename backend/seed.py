from sqlalchemy.orm import Session
from app.database import SessionLocal, engine
from app import models, auth, crud, schemas

models.Base.metadata.create_all(bind=engine)

def seed():
    db = SessionLocal()
    # Create Admin
    admin = crud.get_user_by_email(db, "admin@college.com")
    if not admin:
        crud.create_user(db, schemas.UserCreate(
            email="admin@college.com",
            name="Admin User",
            password="adminpassword",
            role=models.UserRole.ADMIN
        ))
        print("Admin created")

    # Create Group
    group = db.query(models.Group).filter(models.Group.name == "CS-2026").first()
    if not group:
        group = models.Group(name="CS-2026")
        db.add(group)
        db.commit()
        db.refresh(group)
        print("Group created")

    # Create Student
    student = crud.get_user_by_email(db, "student@college.com")
    if not student:
        crud.create_user(db, schemas.UserCreate(
            email="student@college.com",
            name="Student User",
            password="studentpassword",
            role=models.UserRole.STUDENT,
            group_id=group.id
        ))
        print("Student created")

    # Create Teacher
    teacher = crud.get_user_by_email(db, "teacher@college.com")
    if not teacher:
        crud.create_user(db, schemas.UserCreate(
            email="teacher@college.com",
            name="Teacher User",
            password="teacherpassword",
            role=models.UserRole.TEACHER
        ))
        print("Teacher created")

    db.close()

if __name__ == "__main__":
    seed()
