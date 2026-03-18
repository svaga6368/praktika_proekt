from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session
from typing import List
import os
from . import models, schemas, crud, auth, database
from .database import engine

models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="College Management API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# API Endpoints
@app.post("/token", response_model=schemas.Token)
async def login_for_access_token(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(database.get_db)):

    print(f"--- LOGIN ATTEMPT ---")
    print(f"Received Username: '{form_data.username}'")
    print(f"Received Password length: {len(form_data.password)}")
    
    user = crud.get_user_by_email(db, email=form_data.username)
    if not user:
        print("Error: User not found in database.")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
        
    is_valid = auth.verify_password(form_data.password, user.password_hash)
    print(f"Password verification result: {is_valid}")
    
    if not is_valid:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
        
    access_token = auth.create_access_token(data={"sub": user.email})
    print("Login successful! Token generated.")
    return {"access_token": access_token, "token_type": "bearer"}

@app.post("/register", response_model=schemas.User)
def register_user(user: schemas.UserCreate, db: Session = Depends(database.get_db)):
    db_user = crud.get_user_by_email(db, email=user.email)
    if db_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    return crud.create_user(db=db, user=user)

@app.get("/users/me", response_model=schemas.User)
async def read_users_me(current_user: models.User = Depends(auth.get_current_user)):
    return current_user

@app.get("/users", response_model=List[schemas.User])
def read_all_users(db: Session = Depends(database.get_db), admin: models.User = Depends(auth.check_role(["admin"]))):
    return crud.get_all_users(db)

@app.put("/users/{user_id}/role")
def change_user_role(user_id: int, role: str, db: Session = Depends(database.get_db), admin: models.User = Depends(auth.check_role(["admin"]))):
    user = crud.update_user_role(db, user_id, role)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return {"status": "success", "role": role}

@app.get("/teacher/analytics")
def get_teacher_analytics(db: Session = Depends(database.get_db), teacher: models.User = Depends(auth.check_role(["teacher"]))):
    tests = crud.get_teacher_tests(db, teacher.id)
    results = crud.get_test_results_for_teacher(db, teacher.id)
    
    total_tests = len(tests)
    total_submissions = len(results)
    avg_score = 0
    if total_submissions > 0:
        total_percent = sum((r.score / r.total_questions) * 100 for r in results if r.total_questions > 0)
        avg_score = total_percent / total_submissions

    return {
        "total_tests": total_tests,
        "total_submissions": total_submissions,
        "average_score": round(avg_score, 1)
    }


# --- Schedule ---
@app.get("/schedule/{group_id}", response_model=List[schemas.ScheduleItem])
def read_schedule(group_id: int, db: Session = Depends(database.get_db), current_user: models.User = Depends(auth.get_current_user)):
    return crud.get_schedule_by_group(db, group_id=group_id)

@app.post("/schedule", response_model=schemas.ScheduleItem)
def create_schedule(item: schemas.ScheduleItemBase, db: Session = Depends(database.get_db), admin: models.User = Depends(auth.check_role(["admin"]))):
    return crud.create_schedule_item(db, item=item)

# --- Tests ---
@app.get("/tests", response_model=List[schemas.Test])
def read_tests(db: Session = Depends(database.get_db), current_user: models.User = Depends(auth.get_current_user)):
    return crud.get_tests(db)

@app.post("/tests", response_model=schemas.Test)
def create_test(test: schemas.TestCreate, db: Session = Depends(database.get_db), teacher: models.User = Depends(auth.check_role(["teacher", "admin"]))):
    return crud.create_test(db, test=test)

@app.post("/tests/submit", response_model=schemas.TestResult)
def submit_test(result: schemas.TestResultBase, db: Session = Depends(database.get_db), student: models.User = Depends(auth.check_role(["student"]))):
    return crud.create_test_result(db, result=result, user_id=student.id)

# --- Mood Log ---
@app.post("/mood", response_model=schemas.MoodLog)
def log_mood(log: schemas.MoodLogBase, db: Session = Depends(database.get_db), student: models.User = Depends(auth.check_role(["student"]))):
    return crud.create_mood_log(db, log=log, user_id=student.id)

@app.get("/mood", response_model=List[schemas.MoodLog])
def read_mood(db: Session = Depends(database.get_db), student: models.User = Depends(auth.check_role(["student"]))):
    return crud.get_mood_logs(db, user_id=student.id)

# --- Medical Documents ---
@app.post("/medical", response_model=schemas.MedicalDocument)
def create_medical(doc: schemas.MedicalDocumentBase, db: Session = Depends(database.get_db), student: models.User = Depends(auth.check_role(["student"]))):
    return crud.create_medical_document(db, doc=doc, user_id=student.id)

@app.get("/medical", response_model=List[schemas.MedicalDocument])
def read_medical(db: Session = Depends(database.get_db), current_user: models.User = Depends(auth.get_current_user)):
    if current_user.role == "student":
        return crud.get_medical_documents(db, user_id=current_user.id)
    return crud.get_medical_documents(db)

@app.put("/medical/{doc_id}", response_model=schemas.MedicalDocument)
def update_medical(doc_id: int, update: schemas.MedicalDocumentUpdate, db: Session = Depends(database.get_db), admin: models.User = Depends(auth.check_role(["admin"]))):
    doc = crud.update_medical_document(db, doc_id=doc_id, update=update)
    if not doc:
        raise HTTPException(status_code=404, detail="Document not found")
    return doc

# --- FRONTEND (Static Files) ---
# Цей код має бути в самому кінці! Він каже FastAPI роздавати Flutter-сайт, якщо запит не підійшов під жодне API.
if os.path.isdir("static"):
    app.mount("/", StaticFiles(directory="static", html=True), name="static")
