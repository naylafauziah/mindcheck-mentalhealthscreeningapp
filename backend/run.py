from app import create_app
import logging
import sys

# Configure logging to stdout
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[logging.StreamHandler(sys.stdout)]
)
logger = logging.getLogger(__name__)

def run_server():
    logger.info("Initializing application...")
    try:
        app = create_app()
        logger.info("Application initialized successfully.")
        
        @app.route('/health')
        def health_check():
            return {"status": "ok"}, 200

        logger.info("Starting Flask server on http://0.0.0.0:5000")
        app.run(debug=False, host='0.0.0.0', port=5000, use_reloader=False)
    except Exception as e:
        logger.error(f"Failed to run server: {e}")
        sys.exit(1)

if __name__ == '__main__':
    run_server()
