import os
import glob

def collect_sql_tasks(base_path, reference_base_path, folders=range(1, 4)):
    tasks = []

    for i in folders:
        folder_name = f"f{i}"
        reference_result_path = os.path.join(reference_base_path, f"1_{i}.pkl")
        folder_path = os.path.join(base_path, "sql_scripts", folder_name)

        if not os.path.exists(folder_path):
            print(f"Skipping missing folder: {folder_path}")
            continue

        subfolders = [d for d in os.listdir(folder_path) if os.path.isdir(os.path.join(folder_path, d))]

        for subfolder in subfolders:
            subfolder_path = os.path.join(folder_path, subfolder)
            sql_files = sorted(glob.glob(os.path.join(subfolder_path, "*.sql")))

            if not sql_files:
                continue

            for file_path in sql_files:
                tasks.append({
                    "sql_path": file_path,
                    "reference_path": reference_result_path,
                    "folder": folder_name,
                    "model": subfolder,
                    "filename": os.path.basename(file_path)
                })
    
    print(f"Összesen {len(tasks)} SQL fájl betöltésre előkészítve.")
    return tasks