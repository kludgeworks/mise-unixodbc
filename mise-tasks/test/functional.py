#!/usr/bin/env -S uv run
# /// script
# dependencies = [
#     "pytest",
#     "pyodbc"
# ]
# ///
#MISE description="Database integration test using pyodbc"
#MISE depends=["test:install"]

import pyodbc
import pytest

def test_database_connection():
    """Test unixODBC functionality with actual SQLite database round-trip"""
    print("\n2. Testing unixODBC database functionality:")
    

    sqlite_connection_string= "DRIVER={SQLite};Database=:memory:"
    
    conn = None    
    
    try:
        conn = pyodbc.connect(sqlite_connection_string)
    except pyodbc.Error:
        pytest.fail("Could not establish SQLite ODBC connection - unixODBC may not be functional")
    
    # Now test the actual database round-trip
    try:
        cursor = conn.cursor()

        # Execute a SELECT query to verify full functionality
        cursor.execute("SELECT datetime('now') as current_time, 'Hello unixODBC!' as message")
        result = cursor.fetchone()
        
        current_time = result.current_time
        message = result.message
        
        # Assertions to verify we got expected results
        assert current_time is not None, "Expected a timestamp from the query"
        assert len(current_time) > 0, "Expected non-empty timestamp string"
        assert message == "Hello unixODBC!", f"Expected 'Hello unixODBC!', got '{message}'"
        
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()


if __name__ == "__main__":
    import sys
    
    # Run pytest on this file
    sys.exit(pytest.main([__file__, "-v"]))